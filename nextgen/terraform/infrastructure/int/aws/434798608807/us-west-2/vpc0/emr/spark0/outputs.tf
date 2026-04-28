output "aws_key_pair_key_name" {
  value       = local.cluster_config["key_name"]
  description = "Name of SSH key"
}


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

output "cluster_id" {
  value       = module.spark0_cluster.cluster_id
  description = "EMR cluster ID"
}

output "cluster_name" {
  value       = module.spark0_cluster.cluster_name
  description = "EMR cluster name"
}

output "cluster_master_public_dns" {
  value       = module.spark0_cluster.master_public_dns
  description = "Master public DNS"
}

output "additional_master_security_groups" {
  value       = module.spark0_cluster.additional_master_security_groups
  description = "Master security group ID"
}

output "additional_slave_security_groups" {
  value       = module.spark0_cluster.additional_slave_security_groups
  description = "Slave security group ID"
}

output "cluster_master_host" {
  value       = module.spark0_cluster.master_host
  description = "Name of the cluster CNAME record for the master nodes in the parent DNS zone"
}

output "shared_key" {
  value = local.shared_key
}


output "emr_applications" {
  value = module.spark0_cluster.emr_applications
}

output "emr_configurations" {
  value = module.spark0_cluster.emr_configurations
}
