output "db_instance_endpoint" {
  value = module.rds.db_instance_endpoint
}

output "db_instance_endpoint_port" {
  value = module.rds.db_instance_port
}

output "db_instance_id" {
  value = module.rds.db_instance_id
}

output "s3_warehouse_bucket_name" {
  value=  module.s3_warehouse.bucket_name
}

output "s3_warehouse_bucket_arn" {
  value=  module.s3_warehouse.bucket_arn
}

output "s3_warehouse_bucket_id" {
  value=  module.s3_warehouse.bucket_id
}

output "s3_warehouse_bucket_domain_name" {
  value=  module.s3_warehouse.bucket_domain_name
}

output "rds_master_user" {
  value = module.rds.master_rds_user
}
