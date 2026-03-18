# ------------------------------------------------------------------------------
# Security Groups Module - Variables
# ------------------------------------------------------------------------------

variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "web_port" {
  description = "Port for web tier application"
  type        = number
  default     = 80
}

variable "app_port" {
  description = "Port for app tier application"
  type        = number
  default     = 8080
}

variable "db_port" {
  description = "Port for database connections"
  type        = number
  default     = 5432
}

variable "bastion_allowed_cidrs" {
  description = "List of CIDR blocks allowed to SSH into the bastion host"
  type        = list(string)
  default     = []
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
