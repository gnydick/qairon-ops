output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_name" {
  value = module.vpc.name
}

output "eks_node_sg_ids" {
  value = tomap({
    for k, cluster in module.eks_targets : k => cluster.eks_node_sg
  })
}

output "private_subnet_cidrs" {
  value = module.networking.private_subnet_cidrs
}

output "public_subnet_cidrs" {
  value = module.networking.public_subnet_cidrs
}

output "private_subnet_ids" {
  value = module.networking.private_subnet_ids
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

output "secrets" {
  value = module.vpc_admin_secret.secrets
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

output "stack_security_group_ids" {
  value = tomap({
    for k, eks_target in module.eks_targets : k => eks_target.stack_security_group_ids
  })
}

output "nodegroup-instance-roles" {
  value = tomap({
    for nodegroup_name, nodegroup in module.eks_targets : nodegroup_name => nodegroup.nodegroup-instance-roles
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

output "cluster_arns" {
  value = tomap({
    for k, cluster in module.eks_targets : k => cluster.cluster_arn
  })
}

output "vpce_ecr_dkr_sg_ids" {
  value = aws_vpc_endpoint.ecr-dkr-endpoint.security_group_ids
}

output "vpce_ecr_api_sg_ids" {
  value = aws_vpc_endpoint.ecr-api-endpoint.security_group_ids
}

output "eks_q_tags" {
  value = tomap({
    for k, v in module.eks_targets : k => v.q_tags
  })
}

