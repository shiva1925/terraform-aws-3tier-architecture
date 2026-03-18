# ------------------------------------------------------------------------------
# ALB Module - Outputs
# ------------------------------------------------------------------------------

output "external_alb_arn" {
  description = "ARN of the external ALB"
  value       = aws_lb.external.arn
}

output "external_alb_dns_name" {
  description = "DNS name of the external ALB"
  value       = aws_lb.external.dns_name
}

output "external_alb_zone_id" {
  description = "Zone ID of the external ALB"
  value       = aws_lb.external.zone_id
}

output "web_target_group_arn" {
  description = "ARN of the web tier target group"
  value       = aws_lb_target_group.web.arn
}

output "internal_alb_arn" {
  description = "ARN of the internal ALB"
  value       = aws_lb.internal.arn
}

output "internal_alb_dns_name" {
  description = "DNS name of the internal ALB"
  value       = aws_lb.internal.dns_name
}

output "app_target_group_arn" {
  description = "ARN of the app tier target group"
  value       = aws_lb_target_group.app.arn
}
