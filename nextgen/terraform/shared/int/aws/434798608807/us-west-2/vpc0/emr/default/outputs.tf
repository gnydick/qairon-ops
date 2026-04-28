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


output "s3_data_bucket_name" {
value = module.s3_data.bucket_name
}

output "s3_data_bucket_arn" {
value = module.s3_data.bucket_arn
}

output "s3_data_bucket_id" {
value = module.s3_data.bucket_id
}

output "s3_data_bucket_domain_name" {
value = module.s3_data.bucket_domain_name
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

output "additional_master_security_groups" {
  value = toset([
    for sg in aws_security_group.additional_master_sg.*.id : sg
  ])
}

output "additional_slave_security_groups" {
  value = toset([
    for sg in aws_security_group.additional_slave_sg.*.id : sg
  ])
}


output "rds_master_user" {
  value     = module.rds.master_rds_user
  sensitive = true
}

output "rds_master_password_secret_id" {
  value = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
}


output "emr_service_sg_id" {
  value = aws_security_group.managed_service_access.id
}

output "managed_master_sg_id" {
  value = aws_security_group.managed_master.id
}

output "managed_slave_sg_id" {
  value = aws_security_group.managed_slave.id
}
