output "aws_key_pair_key_name" {
  value       = local.cluster_config["key_name"]
  description = "Name of SSH key"
}

output "cluster_id" {
  value       = module.central-metastore.cluster_id
  description = "EMR cluster ID"
}

output "cluster_name" {
  value       = module.central-metastore.cluster_name
  description = "EMR cluster name"
}

output "cluster_master_public_dns" {
  value       = module.central-metastore.cluster_master_public_dns
  description = "Master public DNS"
}

output "additional_master_security_groups" {
  value       = module.central-metastore.additional_master_security_groups
  description = "Master security group ID"
}

output "additional_slave_security_groups" {
  value       = module.central-metastore.additional_slave_security_groups
  description = "Slave security group ID"
}

output "cluster_master_host" {
  value       = module.central-metastore.cluster_master_host
  description = "Name of the cluster CNAME record for the master nodes in the parent DNS zone"
}

output "shared_key" {
  value = local.shared_key
}


output "emr_applications" {
  value = module.central-metastore.emr_applications
}

output "emr_configurations" {
  value = module.central-metastore.emr_configurations
}


output "metastore_host" {
  value = module.central-metastore.cluster_master_public_dns
}
output "local_paths" {
  value = local.paths
}
output "local_base" {
  value = local.base
}
output "local_base_key" {
  value = local.base_key
}
output "local_cur_dir" {
  value = local.cur_dir
}
output "local_shared" {
  value = local.shared
}
output "local_shared_key" {
  value = local.shared_key
}
output "local_tenant_key" {
  value = local.tenant_key
}

output "metastore_fqdn" {
  value = module.central-metastore.metastore_fqdn
}

output "hive-user-username" {
  value     = module.central-metastore.hive-user-username
  sensitive = true
}

output "hive-user-password" {
  value     = module.central-metastore.hive-user-password
  sensitive = true
}

output "cluster_config" {
  value = module.central-metastore.cluster_config
  sensitive = true
}
