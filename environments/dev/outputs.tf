# ------------------------------------------------------------------------------
# Development Environment - Outputs
# ------------------------------------------------------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "external_alb_dns" {
  description = "DNS name of the external ALB (access your application here)"
  value       = module.alb.external_alb_dns_name
}

output "internal_alb_dns" {
  description = "DNS name of the internal ALB"
  value       = module.alb.internal_alb_dns_name
}

output "rds_endpoint" {
  description = "RDS connection endpoint"
  value       = module.rds.db_endpoint
  sensitive   = true
}

output "cloudwatch_dashboard_url" {
  description = "URL to the CloudWatch dashboard"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${module.cloudwatch.dashboard_name}"
}

output "nat_gateway_ips" {
  description = "NAT Gateway public IPs"
  value       = module.vpc.nat_gateway_ips
}
