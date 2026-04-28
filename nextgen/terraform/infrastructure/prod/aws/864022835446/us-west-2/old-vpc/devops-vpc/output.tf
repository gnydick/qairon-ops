output "bucket_name" {
  value = module.vpc_flow_logs_bucket.bucket_name
}

output "bucket_arn" {
  value = module.vpc_flow_logs_bucket.bucket_arn
}