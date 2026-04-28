output "eks_node_sg" {
  value = module.cluster.nodes_security_group_id
}

output "cluster_oidc_provider_arn" {
  value = module.cluster.cluster_oidc_provider_arn
}

output "cluster_oidc_issuer_url" {
  value = module.cluster.cluster_oidc_issuer_url
}

output "cluster_oidc_providers" {
  value = module.cluster.cluster_oidc_provider
}

output "nodegroup-instance-roles" {
  value = tomap({
    for nodegroup_name, nodegroup in module.eks-managed-nodegroup : nodegroup_name => nodegroup.workers_role_name
  })
}

output "stack_security_group_ids" {
  value = tomap({
  for k, nodegroup in module.eks-managed-nodegroup : k => nodegroup.security_group_id
  })
}

output "nodegroup_role_arns" {
  value = tomap({
  for k, nodegroup in module.eks-managed-nodegroup : k => nodegroup.workers_role_arn
  })
}

output "nodegroup_role_names" {
  value = tomap({
  for k, nodegroup in module.eks-managed-nodegroup : k => nodegroup.workers_role_name
  })
}

output "cluster_arn" {
  value = module.cluster.cluster_arn
}

output "q_tags" {
  value = module.cluster.q_tags
}
