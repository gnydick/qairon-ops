output "iam_role_arn" {
  description = "ARN of IAM role"
  value       = module.base-job.role_arn
}

output "iam_role_name" {
  description = "Name of IAM role"
  value       = module.base-job.role_name
}

output "service_account" {
  description = "Service Account"
  value       = var.service_account
}