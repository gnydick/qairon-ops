output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "eks_node_sg_ids" {
  value = tomap({
    for k, cluster in module.eks_targets : k => cluster.eks_node_sg
  })
}

output "private_subnet_ids" {
  value = module.networking.private_subnet_ids
}

output "private_subnet_cidrs" {
  value = module.networking.private_subnet_cidrs
}

output "public_subnet_cidrs" {
  value = module.networking.public_subnet_cidrs
}

output "public_subnet_ids" {
  value = module.networking.public_subnet_ids
}

output "private_route_table_ids" {
  value = module.networking.private_route_table_ids
}

output "public_route_table_ids" {
  value = module.networking.public_route_table_ids
}

output "network_acl_id" {
  value = module.networking.aws_network_acl_id
}


output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "default_security_group_id" {
  description = "The ID of the security group created by default on VPC creation"
  value       = module.vpc.default_security_group_id
}

output "default_network_acl_id" {
  description = "The ID of the default network ACL"
  value       = module.vpc.default_network_acl_id
}

output "default_route_table_id" {
  description = "The ID of the default route table"
  value       = module.vpc.default_route_table_id
}

output "cluster_oidc_provider_arns" {
  value = tomap({
    for k, cluster in module.eks_targets : k => cluster.cluster_oidc_provider_arn
  })
}

output "cluster_oidc_issuer_urls" {
  value = tomap({
    for k, cluster in module.eks_targets : k => cluster.cluster_oidc_issuer_url
  })
}

output "cluster_oidc_providers" {
  value = tomap({
    for k, cluster in module.eks_targets : k => cluster.cluster_oidc_providers
  })
}

output "secrets" {
  value = module.vpc_admin_secret.secrets
}

output "stack_security_group_ids" {
  value = tomap({
    for k, eks_target in module.eks_targets : k => eks_target.stack_security_group_ids
  })
}

output "cluster_arns" {
  value = tomap({
    for k, cluster in module.eks_targets : k => cluster.cluster_arn
  })
}

output "eks_nodegroup_role_arns" {
  value = tomap({
    for k, cluster in module.eks_targets : k => cluster.nodegroup_role_arns
  })
}

output "eks_nodegroup_role_names" {
  value = tomap({
    for k, cluster in module.eks_targets : k => cluster.nodegroup_role_names
  })
}
