output "cluster_id" {
  value       = module.central-metastore.cluster_id
  description = "EMR cluster ID"
}

output "cluster_name" {
  value       = module.central-metastore.cluster_name
  description = "EMR cluster name"
}

output "cluster_master_public_dns" {
  value       = module.central-metastore.master_public_dns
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
  value       = module.central-metastore.master_host
  description = "Name of the cluster CNAME record for the master nodes in the parent DNS zone"
}



output "emr_applications" {
  value = module.central-metastore.emr_applications
}

output "emr_configurations" {
  value = module.central-metastore.emr_configurations
}


output "metastore_host" {
  value = module.central-metastore.master_public_dns
}

output "metastore_fqdn" {
  value = module.central-metastore.master_host
}

output "hive-user" {
  value     = module.hive-metastore.hive-user
  sensitive = true
}

output "hive-user-password" {
  value     = module.hive-metastore.hive-user-password
  sensitive = true
}

output "hive-user-username" {
  value     =  module.hive-metastore.hive-user-username
  sensitive = true
}


output "cluster_config" {
  value     = local.cluster_config
  sensitive = true
}


