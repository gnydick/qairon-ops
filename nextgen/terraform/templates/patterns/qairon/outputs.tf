output "iam_role_arn" {
  description = "ARN of IAM role"
  value       = module.qairon-sa-iam-role.role_arn
}

output "iam_role_name" {
  description = "Name of IAM role"
  value       = module.qairon-sa-iam-role.role_name
}

output "master_user" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_master_username
  })
}

output "master_passwd" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_master_password
  })
  sensitive = true
}

output "db_instance_name" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_database_name
  })
}


output "db_arn" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_arn
  })
}

output "db_cluster_endpoint" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_endpoint
  })
}

output "db_instance_endpoints" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_instance_endpoints
  })
}

output "db_cluster_port" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_port
  })
}


output "db_cluster_instance_ids" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_instance_ids
  })
}

output "db_cluster_id" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_id
  })
}

output "db_cluster_hosted_zone_id" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_hosted_zone_id
  })
}

output "db_cluster_reader_endpoint" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_reader_endpoint
  })
}

output "db_cluster_engine_version" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_engine_version
  })
}

output "db_cluster_resource_id" {
  value = tomap({
    for k, v in module.db : k => v.this_rds_cluster_resource_id
  })
}
