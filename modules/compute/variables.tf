# ------------------------------------------------------------------------------
# Compute Module - Variables
# ------------------------------------------------------------------------------

variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

# Web Tier Configuration
variable "web_instance_type" {
  description = "EC2 instance type for web tier"
  type        = string
  default     = "t3.micro"
}

variable "web_asg_min" {
  description = "Minimum number of web tier instances"
  type        = number
  default     = 1
}

variable "web_asg_max" {
  description = "Maximum number of web tier instances"
  type        = number
  default     = 4
}

variable "web_asg_desired" {
  description = "Desired number of web tier instances"
  type        = number
  default     = 2
}

variable "web_port" {
  description = "Port for web tier application"
  type        = number
  default     = 80
}

variable "web_volume_size" {
  description = "EBS volume size for web tier instances (GB)"
  type        = number
  default     = 20
}

variable "web_subnet_ids" {
  description = "List of subnet IDs for web tier instances"
  type        = list(string)
}

variable "web_security_group_id" {
  description = "Security group ID for web tier instances"
  type        = string
}

variable "web_target_group_arn" {
  description = "Target group ARN for web tier"
  type        = string
}

variable "web_alb_resource_label" {
  description = "ALB resource label for request count scaling policy"
  type        = string
  default     = ""
}

# App Tier Configuration
variable "app_instance_type" {
  description = "EC2 instance type for app tier"
  type        = string
  default     = "t3.micro"
}

variable "app_asg_min" {
  description = "Minimum number of app tier instances"
  type        = number
  default     = 1
}

variable "app_asg_max" {
  description = "Maximum number of app tier instances"
  type        = number
  default     = 4
}

variable "app_asg_desired" {
  description = "Desired number of app tier instances"
  type        = number
  default     = 2
}

variable "app_port" {
  description = "Port for app tier application"
  type        = number
  default     = 8080
}

variable "app_volume_size" {
  description = "EBS volume size for app tier instances (GB)"
  type        = number
  default     = 20
}

variable "app_subnet_ids" {
  description = "List of subnet IDs for app tier instances"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Security group ID for app tier instances"
  type        = string
}

variable "app_target_group_arn" {
  description = "Target group ARN for app tier"
  type        = string
}

# Shared Configuration
variable "instance_profile_arn" {
  description = "IAM instance profile ARN for EC2 instances"
  type        = string
}

variable "internal_alb_dns_name" {
  description = "DNS name of the internal ALB (for web tier to connect to app tier)"
  type        = string
}

variable "db_host" {
  description = "Database hostname (for app tier to connect to database)"
  type        = string
  default     = ""
}

variable "db_name" {
  description = "Database name (for app tier to connect to database)"
  type        = string
  default     = ""
}

variable "cpu_target_value" {
  description = "Target CPU utilization for auto scaling"
  type        = number
  default     = 70
}

variable "request_count_target_value" {
  description = "Target request count per target for auto scaling"
  type        = number
  default     = 1000
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
