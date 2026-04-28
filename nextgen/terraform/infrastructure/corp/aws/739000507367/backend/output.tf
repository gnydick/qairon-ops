output "state_bucket_name" {
  value = module.tfstate_s3_bucket.bucket_name
}

output "state_bucket_arn" {
  value = module.tfstate_s3_bucket.bucket_arn
}