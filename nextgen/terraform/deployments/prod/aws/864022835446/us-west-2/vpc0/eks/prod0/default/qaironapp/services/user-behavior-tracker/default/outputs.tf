output "iam_role_arn" {
  description = "ARN of IAM role"
  value       = module.user-behavior-tracker-pattern.iam_role_arn
}

output "iam_role_name" {
  description = "Name of IAM role"
  value       = module.user-behavior-tracker-pattern.iam_role_name
}

output "secrets" {
  value = module.user-behavior-tracker-pattern.secrets
}