output "iam_role_arn" {
  description = "ARN of IAM role"
  value       = module.atlantis.role_arn
}

output "iam_role_name" {
  description = "Name of IAM role"
  value       = module.atlantis.role_name
}

output "secrets" {
  value = module.atlantis-secrets.secrets
}