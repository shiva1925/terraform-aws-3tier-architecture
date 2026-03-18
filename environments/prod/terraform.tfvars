project_name = "three-tier-app"
aws_region   = "us-east-1"
owner        = "devops-team"
vpc_cidr     = "10.2.0.0/16"

bastion_allowed_cidrs = [] # Restrict to VPN/office IPs in production
certificate_arn       = "" # Set to your ACM certificate ARN
alarm_email           = "" # Set to your team's email
