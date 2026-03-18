# ------------------------------------------------------------------------------
# IAM Module - Variables
# ------------------------------------------------------------------------------

variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "static_assets_bucket_arn" {
  description = "ARN of the S3 bucket for static assets"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
