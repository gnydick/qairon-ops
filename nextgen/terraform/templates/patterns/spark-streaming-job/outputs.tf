output "iam_role_arn" {
  description = "ARN of IAM role"
  value       = module.streaming-job.role_arn
}

output "iam_role_name" {
  description = "Name of IAM role"
  value       = module.streaming-job.role_name
}