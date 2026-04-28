output "velero_role_arn" {
  value = module.velero-sa.role_arn
}

output "velero_role_name" {
  value = module.velero-sa.role_name
}

output "velero_bucket_name" {
  value = module.velero-backup-bucket.bucket_name
}