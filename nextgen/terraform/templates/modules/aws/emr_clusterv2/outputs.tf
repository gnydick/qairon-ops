output "cluster_id" {
  value       = aws_emr_cluster.default.id
  description = "EMR cluster ID"
}

output "cluster_name" {
  value       = aws_emr_cluster.default.name
  description = "EMR cluster name"
}

output "master_public_dns" {
  value       = aws_emr_cluster.default.master_public_dns
  description = "Master public DNS"
}

output "additional_master_security_groups" {
  value       = var.ec2_attr_config.additional_master_security_groups
  description = "Master security group ID"
}

output "additional_slave_security_groups" {
  value       = var.ec2_attr_config.additional_slave_security_groups
  description = "Slave security group ID"
}

output "master_host" {
  value       = aws_route53_record.default.fqdn
  description = "Name of the cluster CNAME record for the master nodes in the parent DNS zone"
}

output "ec2_role" {
  value       = aws_iam_role.ec2.name
  description = "Role name of EMR EC2 instances so users can attach more policies"
}


output "shared_key" {
  value = var.shared_key
}


output "emr_applications" {
  value = aws_emr_cluster.default.applications
}

output "emr_configurations" {
  value = aws_emr_cluster.default.configurations
}

output "ec2_attr_config" {
  value = var.ec2_attr_config
}

