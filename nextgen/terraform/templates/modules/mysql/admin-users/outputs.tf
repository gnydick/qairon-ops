output "s3_log_storage_bucket_domain_name" {
  value       = data.terraform_remote_state.shared.outputs.s3_log_bucket_domain_name
  description = "FQDN of bucket"
}

output "s3_log_storage_bucket_id" {
  value       = data.terraform_remote_state.shared.outputs.s3_log_bucket_id
  description = "Bucket Name (aka ID)"
}

output "s3_log_storage_bucket_arn" {
  value       = data.terraform_remote_state.shared.outputs.s3_log_bucket_arn
  description = "Bucket ARN"
}


output "shared_key" {
  value = var.shared_key
}


output "hive-user" {
#  value     = mysql_user.db-admin-user.user
  sensitive = true

  value = tomap({
    for k, v in mysql_user.db-admin-users : k => v.user
  })
}

output "hive-user-password" {
  value     = random_password.db-admin-user-password.result
  sensitive = true
}

output "hive-user-username" {
  value = tomap({
    for k, v in mysql_user.db-admin-users : k => v.user
  })
  sensitive = true
}


