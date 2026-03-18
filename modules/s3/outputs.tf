# ------------------------------------------------------------------------------
# S3 Module - Outputs
# ------------------------------------------------------------------------------

output "static_assets_bucket_id" {
  description = "ID of the static assets S3 bucket"
  value       = aws_s3_bucket.static_assets.id
}

output "static_assets_bucket_arn" {
  description = "ARN of the static assets S3 bucket"
  value       = aws_s3_bucket.static_assets.arn
}

output "static_assets_bucket_domain" {
  description = "Domain name of the static assets S3 bucket"
  value       = aws_s3_bucket.static_assets.bucket_regional_domain_name
}

output "alb_logs_bucket_id" {
  description = "ID of the ALB access logs S3 bucket"
  value       = aws_s3_bucket.alb_logs.id
}

output "alb_logs_bucket_arn" {
  description = "ARN of the ALB access logs S3 bucket"
  value       = aws_s3_bucket.alb_logs.arn
}

output "flow_logs_bucket_id" {
  description = "ID of the VPC Flow Logs S3 bucket"
  value       = aws_s3_bucket.flow_logs.id
}

output "flow_logs_bucket_arn" {
  description = "ARN of the VPC Flow Logs S3 bucket"
  value       = aws_s3_bucket.flow_logs.arn
}
