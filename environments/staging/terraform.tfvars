project_name = "three-tier-app"
aws_region   = "us-east-1"
owner        = "devops-team"
vpc_cidr     = "10.1.0.0/16"

bastion_allowed_cidrs = [] # No bastion in staging by default
certificate_arn       = ""
alarm_email           = ""
