output "default_master_user" {
  value = module.qairon.master_passwd
  sensitive = true
}

output "default_master_passwd" {
  value = module.qairon.master_passwd
  sensitive = true
}

output "default_db_name" {
  value = module.qairon.db_instance_name
}


output "default_db_arn" {
  value = module.qairon.db_arn
}

output "default_db_cluster_endpoint" {
  value = module.qairon.db_cluster_endpoint
}

output "default_db_instance_endpoints" {
  value = module.qairon.db_instance_endpoints
}

output "default_db_cluster_port" {
  value = module.qairon.db_cluster_port
}


output "default_db_cluster_instance_ids" {
  value = module.qairon.db_cluster_instance_ids
}

output "default_db_cluster_id" {
  value = module.qairon.db_cluster_id
}

output "default_db_cluster_hosted_zone_id" {
  value = module.qairon.db_cluster_hosted_zone_id
}

output "default_db_cluster_reader_endpoint" {
  value = module.qairon.db_cluster_reader_endpoint
}

output "default_db_cluster_engine_version" {
  value = module.qairon.db_cluster_engine_version
}

output "default_db_cluster_resource_id" {
  value = module.qairon.db_cluster_resource_id
}
