output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}


#output "private_subnet_ids" {
#  value = module.networking.private_subnet_ids
#}
#
#output "public_subnet_ids" {
#  value = module.networking.public_subnet_ids
#}
#
#output "private_route_table_ids" {
#  value = module.networking.private_route_table_ids
#}
#
#output "public_route_table_ids" {
#  value = module.networking.public_route_table_ids
#}
#
#output "network_acl_id" {
#  value = module.networking.aws_network_acl_id
#}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "secrets" {
  value = module.vpc_admin_secret.secrets
}

#output "cluster_oidc_provider_arns" {
#  value = tomap({
#  for k, cluster in module.eks_targets : k => cluster.cluster_oidc_provider_arn
#  })
#}
#
#output "cluster_oidc_issuer_urls" {
#  value = tomap({
#  for k, cluster in module.eks_targets : k => cluster.cluster_oidc_issuer_url
#  })
#}
#
#output "cluster_oidc_providers" {
#  value = tomap({
#  for k, cluster in module.eks_targets : k => cluster.cluster_oidc_providers
#  })
#}
#
#output "cluster_arns" {
#  value = tomap({
#  for k, cluster in module.eks_targets : k => cluster.cluster_arn
#  })
#}
#
#output "eks_nodegroup_role_arns" {
#  value = tomap({
#  for k, cluster in module.eks_targets : k => cluster.nodegroup_role_arns
#  })
#}
#
#output "eks_nodegroup_role_names" {
#  value = tomap({
#  for k, cluster in module.eks_targets : k => cluster.nodegroup_role_names
#  })
#}
