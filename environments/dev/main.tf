# ------------------------------------------------------------------------------
# Development Environment - Main Configuration
# Wires all modules together for the dev environment
# ------------------------------------------------------------------------------

locals {
  environment  = "dev"
  project_name = var.project_name
  aws_region   = var.aws_region

  common_tags = {
    Project     = local.project_name
    Environment = local.environment
    ManagedBy   = "terraform"
    Owner       = var.owner
  }
}

# ------------------------------------------------------------------------------
# S3 Module (created first — other modules depend on bucket IDs)
# ------------------------------------------------------------------------------

module "s3" {
  source = "../../modules/s3"

  project_name = local.project_name
  environment  = local.environment
  common_tags  = local.common_tags
}

# ------------------------------------------------------------------------------
# IAM Module
# ------------------------------------------------------------------------------

module "iam" {
  source = "../../modules/iam"

  project_name             = local.project_name
  environment              = local.environment
  static_assets_bucket_arn = module.s3.static_assets_bucket_arn
  common_tags              = local.common_tags
}

# ------------------------------------------------------------------------------
# CloudWatch Module (log groups needed before VPC flow logs)
# ------------------------------------------------------------------------------

module "cloudwatch" {
  source = "../../modules/cloudwatch"

  project_name            = local.project_name
  environment             = local.environment
  aws_region              = local.aws_region
  alarm_email             = var.alarm_email
  log_retention_days      = 14 # Shorter retention for dev
  web_asg_name            = module.compute.web_asg_name
  app_asg_name            = module.compute.app_asg_name
  external_alb_arn_suffix = regex("app/.*", module.alb.external_alb_arn)
  rds_instance_id         = module.rds.db_instance_id
  common_tags             = local.common_tags
}

# ------------------------------------------------------------------------------
# VPC Module
# ------------------------------------------------------------------------------

module "vpc" {
  source = "../../modules/vpc"

  project_name                      = local.project_name
  environment                       = local.environment
  vpc_cidr                          = var.vpc_cidr
  az_count                          = 2 # 2 AZs for dev (cost savings)
  nat_gateway_count                 = 1 # Single NAT for dev (cost savings)
  flow_log_role_arn                 = module.iam.flow_log_role_arn
  flow_log_cloudwatch_log_group_arn = module.cloudwatch.vpc_flow_log_group_arn
  common_tags                       = local.common_tags
}

# ------------------------------------------------------------------------------
# Security Groups Module
# ------------------------------------------------------------------------------

module "security_groups" {
  source = "../../modules/security-groups"

  project_name          = local.project_name
  environment           = local.environment
  vpc_id                = module.vpc.vpc_id
  web_port              = 80
  app_port              = 8080
  db_port               = 5432
  bastion_allowed_cidrs = var.bastion_allowed_cidrs
  common_tags           = local.common_tags
}

# ------------------------------------------------------------------------------
# ALB Module
# ------------------------------------------------------------------------------

module "alb" {
  source = "../../modules/alb"

  project_name           = local.project_name
  environment            = local.environment
  vpc_id                 = module.vpc.vpc_id
  public_subnet_ids      = module.vpc.public_subnet_ids
  private_app_subnet_ids = module.vpc.private_app_subnet_ids
  alb_external_sg_id     = module.security_groups.alb_external_sg_id
  alb_internal_sg_id     = module.security_groups.alb_internal_sg_id
  web_port               = 80
  app_port               = 8080
  certificate_arn        = var.certificate_arn
  enable_access_logs     = true
  access_logs_bucket_id  = module.s3.alb_logs_bucket_id
  common_tags            = local.common_tags
}

# ------------------------------------------------------------------------------
# Compute Module
# ------------------------------------------------------------------------------

module "compute" {
  source = "../../modules/compute"

  project_name = local.project_name
  environment  = local.environment

  # Web tier - minimal for dev
  web_instance_type     = "t3.micro"
  web_asg_min           = 1
  web_asg_max           = 2
  web_asg_desired       = 1
  web_subnet_ids        = module.vpc.private_web_subnet_ids
  web_security_group_id = module.security_groups.web_tier_sg_id
  web_target_group_arn  = module.alb.web_target_group_arn

  # App tier - minimal for dev
  app_instance_type     = "t3.micro"
  app_asg_min           = 1
  app_asg_max           = 2
  app_asg_desired       = 1
  app_subnet_ids        = module.vpc.private_app_subnet_ids
  app_security_group_id = module.security_groups.app_tier_sg_id
  app_target_group_arn  = module.alb.app_target_group_arn

  # Shared
  instance_profile_arn  = module.iam.ec2_instance_profile_arn
  internal_alb_dns_name = module.alb.internal_alb_dns_name
  db_host               = module.rds.db_address
  db_name               = module.rds.db_name
  common_tags           = local.common_tags
}

# ------------------------------------------------------------------------------
# RDS Module
# ------------------------------------------------------------------------------

module "rds" {
  source = "../../modules/rds"

  project_name          = local.project_name
  environment           = local.environment
  private_db_subnet_ids = module.vpc.private_db_subnet_ids
  db_security_group_id  = module.security_groups.database_sg_id

  instance_class        = "db.t3.micro"
  allocated_storage     = 20
  max_allocated_storage = 50
  multi_az              = false # Single AZ for dev (cost savings)
  master_username       = var.db_master_username
  master_password       = var.db_master_password

  performance_insights_enabled = false # Disabled for dev
  monitoring_interval          = 0     # Disabled for dev
  monitoring_role_arn          = module.iam.rds_monitoring_role_arn
  backup_retention_period      = 3 # Shorter retention for dev

  common_tags = local.common_tags
}
