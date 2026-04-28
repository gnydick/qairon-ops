output "tf_state_bucket" {
  value = module.tfstate_s3_bucket.bucket_name
}

output "dynamodb_table_arn" {
  value = module.tfstate_dyndb_lock.dynamodb_table_arn
}


output "dynamodb_table_name" {
  value = module.tfstate_dyndb_lock.dynamodb_table_name
}
