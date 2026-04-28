output "jobset_bucket_names" {
  value = tomap({
    for k, bucket in module.jobset-buckets : k => bucket.bucket_name
  })
}

output "jobset_bucket_arns" {
  value = tomap({
    for k, bucket in module.jobset-buckets : k => bucket.bucket_arn
  })
}

output "stack_name" {
  value = local.jobset_name_prefix
}
