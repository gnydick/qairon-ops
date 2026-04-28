output "logging_bucket_id" {
  description = "The name of the bucket."
  value       = module.logging_bucket.bucket_id
}

output "logging_bucket_name" {
  description = "The bucket domain name"
  value       = module.logging_bucket.bucket_name
}

output "logging_bucket_arn" {
  description = "The ARN of the bucket"
  value       = module.logging_bucket.bucket_arn
}

output "logging_bucket_domain_name" {
  description = "The bucket domain name"
  value       = module.logging_bucket.bucket_domain_name
}

