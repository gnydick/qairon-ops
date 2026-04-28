output "db_instance_endpoint" {
  value = module.hive.db_instance_endpoint
}

output "db_instance_id" {
  value = module.hive.db_instance_id
}

output "db_instance_port" {
  value = module.hive.db_instance_endpoint_port
}

output "s3_runtime_bucket_name" {
  value = module.s3_runtime_storage.bucket_name
}

output "s3_runtime_bucket_arn" {
  value = module.s3_runtime_storage.bucket_arn
}

output "s3_runtime_bucket_id" {
  value = module.s3_runtime_storage.bucket_id
}

output "s3_runtime_bucket_domain_name" {
  value = module.s3_runtime_storage.bucket_domain_name
}

output "s3_log_bucket_name" {
  value = module.s3_log_storage.bucket_name
}

output "s3_log_bucket_arn" {
  value = module.s3_log_storage.bucket_arn
}

output "s3_log_bucket_id" {
  value = module.s3_log_storage.bucket_id
}

output "s3_log_bucket_domain_name" {
  value = module.s3_log_storage.bucket_domain_name
}


output "s3_warehouse_bucket_name" {
  value = module.hive.s3_warehouse_bucket_name
}

output "s3_warehouse_bucket_arn" {
  value = module.hive.s3_warehouse_bucket_arn
}

output "s3_warehouse_bucket_id" {
  value = module.hive.s3_warehouse_bucket_id
}

output "s3_warehouse_bucket_domain_name" {
  value = module.hive.s3_warehouse_bucket_domain_name
}


output "rds_hive_username" {
  value = var.username
}

output "additional_master_sg_id" {
  value = aws_security_group.additional_master_sg.id
}

output "additional_slave_sg_id" {
  value = aws_security_group.additional_slave_sg.id
}

output "rds_master_user" {
  value = module.hive.rds_master_user
  sensitive = true
}
