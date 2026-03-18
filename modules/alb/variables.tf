# ------------------------------------------------------------------------------
# ALB Module - Variables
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
  description = "ID of the VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for external ALB"
  type        = list(string)
}

variable "private_app_subnet_ids" {
  description = "List of private app subnet IDs for internal ALB"
  type        = list(string)
}

variable "alb_external_sg_id" {
  description = "Security group ID for external ALB"
  type        = string
}

variable "alb_internal_sg_id" {
  description = "Security group ID for internal ALB"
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

variable "web_health_check_path" {
  description = "Health check path for web tier"
  type        = string
  default     = "/health"
}

variable "app_health_check_path" {
  description = "Health check path for app tier"
  type        = string
  default     = "/api/health"
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS listener (empty string to skip)"
  type        = string
  default     = ""
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection on ALBs"
  type        = bool
  default     = false
}

variable "enable_access_logs" {
  description = "Enable access logging for ALBs"
  type        = bool
  default     = true
}

variable "access_logs_bucket_id" {
  description = "S3 bucket ID for ALB access logs"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
