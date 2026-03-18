# ------------------------------------------------------------------------------
# Security Groups Module - Outputs
# ------------------------------------------------------------------------------

output "alb_external_sg_id" {
  description = "Security group ID for the external ALB"
  value       = aws_security_group.alb_external.id
}

output "web_tier_sg_id" {
  description = "Security group ID for web tier instances"
  value       = aws_security_group.web_tier.id
}

output "alb_internal_sg_id" {
  description = "Security group ID for the internal ALB"
  value       = aws_security_group.alb_internal.id
}

output "app_tier_sg_id" {
  description = "Security group ID for app tier instances"
  value       = aws_security_group.app_tier.id
}

output "database_sg_id" {
  description = "Security group ID for database instances"
  value       = aws_security_group.database.id
}

output "bastion_sg_id" {
  description = "Security group ID for the bastion host"
  value       = aws_security_group.bastion.id
}
