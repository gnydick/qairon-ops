module "self-managed-nodegroup" {
  source             = "../../../../../../../../templates/modules/aws/per_vpc/eks-nodegroup-self-managed"
  depends_on         = [module.cluster]
  for_each           = var.nodegroup_configs
  cluster_name       = var.eks_config.cluster_name
  nodegroup_config   = var.nodegroup_configs[each.key]
  subnet_ids         = var.private_subnet_ids[var.subnet_mapping[each.key]]
  vpc_id             = var.vpc_id
  global_maps        = var.global_maps
  global_strings     = var.global_strings
  security_group_ids = [module.cluster.nodes_security_group_id]
  controlplane_sg_id = module.cluster.cluster_security_group_id
  vpc_name           = var.vpc_name
}
