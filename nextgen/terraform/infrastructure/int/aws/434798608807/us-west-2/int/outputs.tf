output "vpc_ids" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.vpc_id
  })
}

output "vpc_names" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.vpc_name
  })
}

output "eks_node_sg_ids" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.eks_node_sg_ids
  })
}


output "private_subnet_ids" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.private_subnet_ids
  })
}

output "public_subnet_ids" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.public_subnet_ids
  })
}

output "eks_nodegroup_role_arns" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.eks_nodegroup_role_arns
  })
}

output "eks_nodegroup_role_names" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.eks_nodegroup_role_names
  })
}

output "cluster_arns" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.cluster_arns
  })
}

output "private_route_table_ids" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.private_route_table_ids
  })
}

output "public_route_table_ids" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.public_route_table_ids
  })
}

output "cluster_oidc_provider_arns" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.cluster_oidc_provider_arns
  })
}

output "cluster_oidc_issuer_urls" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.cluster_oidc_issuer_urls
  })
}

output "cluster_oidc_providers" {
  value = tomap({
    for k, cluster in module.vpcs : k => cluster.cluster_oidc_providers
  })
}

output "vpc_cidr" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.vpc_cidr_block
  })
}

#output "main_route_table_id" {
#  value = tomap({
#  for k, vpc in module.vpcs : k => vpc.default_route_table_id
#  })
#}

output "network_acl_id" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.network_acl_id
  })
}

output "secrets" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.secrets
  })
}

output "stack_security_group_ids" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.stack_security_group_ids
  })
}

output "private_subnet_cidrs" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.private_subnet_cidrs
  })
}

output "public_subnet_cidrs" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.public_subnet_cidrs
  })
}

output "nodegroup-instance-roles" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.nodegroup-instance-roles
  })
}

output "vpce_ecr_dkr_sg_ids" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.vpce_ecr_dkr_sg_ids
  })
}

output "vpce_ecr_api_sg_ids" {
  value = tomap({
    for k, vpc in module.vpcs : k => vpc.vpce_ecr_api_sg_ids
  })
}

output "eks_q_tags" {
  value = {
    for k, v in module.vpcs : k => v.eks_q_tags
  }
}

locals {
  eks_q_tags = {
    for k, v in module.vpcs : k => v.eks_q_tags
  }
}
