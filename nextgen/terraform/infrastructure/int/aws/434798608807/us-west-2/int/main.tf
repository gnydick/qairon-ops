module "vpcs" {
  for_each                   = var.vpc_configs
  source                     = "./vpc"
  vpc_config                 = var.vpc_configs[each.key]
  global_maps                = local.global_maps
  global_strings             = local.global_strings
  eks_configs                = local.eks_configs
  nodegroup_configs          = var.nodegroup_configs
  azs                        = var.azs
  public_subnets             = var.public_subnets[each.key]
  private_subnets            = var.private_subnets[each.key]
  k8s_tags                   = var.k8s_tags[each.key]
  subnet_mapping             = var.subnet_mapping
  vpc_admin_secrets          = var.vpc_admin_secrets
  vpc_admin_role_arn         = var.vpc_admin_role_arn
  region                     = var.region
  additional_control_classes = var.additional_control_classes
  base                       = local.base
  environment                = var.environment
  paths                      = local.paths
}

