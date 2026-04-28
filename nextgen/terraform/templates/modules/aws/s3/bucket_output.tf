output "bucket_id" {
  description = "The name of the bucket."
  value       = module.bucket.bucket_id
}

output "bucket_name" {
  description = "The bucket domain name"
  value       = module.bucket.bucket_name
}

output "bucket_arn" {
  description = "The ARN of the bucket"
  value       = module.bucket.bucket_arn
}

output "bucket_domain_name" {
  description = "The bucket domain name"
  value       = module.bucket.bucket_domain_name
}

