# ------------------------------------------------------------------------------
# Development Environment - Variable Values
# Customize these values for your development environment
# ------------------------------------------------------------------------------

project_name = "three-tier-app"
aws_region   = "us-east-1"
owner        = "devops-team"

# Network
vpc_cidr              = "10.0.0.0/16"
bastion_allowed_cidrs = ["0.0.0.0/0"] # Restrict this in real environments

# TLS (leave empty if no certificate)
certificate_arn = ""

# Monitoring
alarm_email = ""

# Database credentials (use terraform.tfvars or environment variables)
# db_master_username = "dbadmin"
# db_master_password = "CHANGE_ME_USE_SECRETS_MANAGER"
