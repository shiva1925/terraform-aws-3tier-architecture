# ------------------------------------------------------------------------------
# CloudWatch Module - Outputs
# ------------------------------------------------------------------------------

output "sns_topic_arn" {
  description = "ARN of the SNS topic for alarms"
  value       = aws_sns_topic.alarms.arn
}

output "vpc_flow_log_group_arn" {
  description = "ARN of the VPC Flow Logs CloudWatch log group"
  value       = aws_cloudwatch_log_group.vpc_flow_logs.arn
}

output "vpc_flow_log_group_name" {
  description = "Name of the VPC Flow Logs CloudWatch log group"
  value       = aws_cloudwatch_log_group.vpc_flow_logs.name
}

output "web_log_group_name" {
  description = "Name of the web tier CloudWatch log group"
  value       = aws_cloudwatch_log_group.web_tier.name
}

output "app_log_group_name" {
  description = "Name of the app tier CloudWatch log group"
  value       = aws_cloudwatch_log_group.app_tier.name
}

output "dashboard_name" {
  description = "Name of the CloudWatch dashboard"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}
