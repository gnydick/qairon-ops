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
  value = module.s3_warehouse.bucket_name
}

output "s3_warehouse_bucket_arn" {
  value = module.s3_warehouse.bucket_arn
}

output "s3_warehouse_bucket_id" {
  value = module.s3_warehouse.bucket_id
}

output "s3_warehouse_bucket_domain_name" {
  value = module.s3_warehouse.bucket_domain_name
}


output "db_instance_endpoint" {
  value = module.rds.db_instance_endpoint
}

output "db_instance_port" {
  value = module.rds.db_instance_port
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
  value     = module.rds.master_rds_user
  sensitive = true
}

output "rds_master_password_secret_id" {
  value = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
}
