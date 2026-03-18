# ------------------------------------------------------------------------------
# Production Environment - Main Configuration
# Full high-availability setup with maximum resilience
# ------------------------------------------------------------------------------

locals {
  environment  = "prod"
  project_name = var.project_name
  aws_region   = var.aws_region

  common_tags = {
    Project     = local.project_name
    Environment = local.environment
    ManagedBy   = "terraform"
    Owner       = var.owner
  }
}

# --- S3 ---
module "s3" {
  source       = "../../modules/s3"
  project_name = local.project_name
  environment  = local.environment
  common_tags  = local.common_tags
}

# --- IAM ---
module "iam" {
  source                   = "../../modules/iam"
  project_name             = local.project_name
  environment              = local.environment
  static_assets_bucket_arn = module.s3.static_assets_bucket_arn
  common_tags              = local.common_tags
}

# --- CloudWatch ---
module "cloudwatch" {
  source                        = "../../modules/cloudwatch"
  project_name                  = local.project_name
  environment                   = local.environment
  aws_region                    = local.aws_region
  alarm_email                   = var.alarm_email
  log_retention_days            = 90 # Extended retention for prod
  web_asg_name                  = module.compute.web_asg_name
  app_asg_name                  = module.compute.app_asg_name
  external_alb_arn_suffix       = regex("app/.*", module.alb.external_alb_arn)
  rds_instance_id               = module.rds.db_instance_id
  rds_max_connections_threshold = 100
  common_tags                   = local.common_tags
}

# --- VPC ---
module "vpc" {
  source                            = "../../modules/vpc"
  project_name                      = local.project_name
  environment                       = local.environment
  vpc_cidr                          = var.vpc_cidr
  az_count                          = 3 # Full 3-AZ deployment
  nat_gateway_count                 = 3 # One NAT per AZ for full HA
  flow_log_role_arn                 = module.iam.flow_log_role_arn
  flow_log_cloudwatch_log_group_arn = module.cloudwatch.vpc_flow_log_group_arn
  common_tags                       = local.common_tags
}

# --- Security Groups ---
module "security_groups" {
  source                = "../../modules/security-groups"
  project_name          = local.project_name
  environment           = local.environment
  vpc_id                = module.vpc.vpc_id
  web_port              = 80
  app_port              = 8080
  db_port               = 5432
  bastion_allowed_cidrs = var.bastion_allowed_cidrs
  common_tags           = local.common_tags
}

# --- ALB ---
module "alb" {
  source                     = "../../modules/alb"
  project_name               = local.project_name
  environment                = local.environment
  vpc_id                     = module.vpc.vpc_id
  public_subnet_ids          = module.vpc.public_subnet_ids
  private_app_subnet_ids     = module.vpc.private_app_subnet_ids
  alb_external_sg_id         = module.security_groups.alb_external_sg_id
  alb_internal_sg_id         = module.security_groups.alb_internal_sg_id
  certificate_arn            = var.certificate_arn
  enable_deletion_protection = true # Protected in production
  enable_access_logs         = true
  access_logs_bucket_id      = module.s3.alb_logs_bucket_id
  common_tags                = local.common_tags
}

# --- Compute ---
module "compute" {
  source       = "../../modules/compute"
  project_name = local.project_name
  environment  = local.environment

  # Web tier - production scale
  web_instance_type     = "t3.medium"
  web_asg_min           = 3
  web_asg_max           = 10
  web_asg_desired       = 3
  web_subnet_ids        = module.vpc.private_web_subnet_ids
  web_security_group_id = module.security_groups.web_tier_sg_id
  web_target_group_arn  = module.alb.web_target_group_arn

  # App tier - production scale
  app_instance_type     = "t3.medium"
  app_asg_min           = 3
  app_asg_max           = 10
  app_asg_desired       = 3
  app_subnet_ids        = module.vpc.private_app_subnet_ids
  app_security_group_id = module.security_groups.app_tier_sg_id
  app_target_group_arn  = module.alb.app_target_group_arn

  instance_profile_arn  = module.iam.ec2_instance_profile_arn
  internal_alb_dns_name = module.alb.internal_alb_dns_name
  db_host               = module.rds.db_address
  db_name               = module.rds.db_name
  cpu_target_value      = 60 # More aggressive scaling in prod
  common_tags           = local.common_tags
}

# --- RDS ---
module "rds" {
  source                = "../../modules/rds"
  project_name          = local.project_name
  environment           = local.environment
  private_db_subnet_ids = module.vpc.private_db_subnet_ids
  db_security_group_id  = module.security_groups.database_sg_id

  instance_class               = "db.r6g.large"
  allocated_storage            = 100
  max_allocated_storage        = 500
  multi_az                     = true # Full HA in production
  master_username              = var.db_master_username
  master_password              = var.db_master_password
  performance_insights_enabled = true
  monitoring_interval          = 30 # More frequent monitoring
  monitoring_role_arn          = module.iam.rds_monitoring_role_arn
  backup_retention_period      = 30 # 30-day retention in prod
  common_tags                  = local.common_tags
}
