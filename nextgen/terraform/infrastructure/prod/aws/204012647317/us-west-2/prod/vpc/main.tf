module "vpc" {
  source         = "../../../../../../../templates/modules/aws/vpc"
  vpc_config     = var.vpc_config
  global_maps    = var.global_maps
  global_strings = var.global_strings
}


module "eks_targets" {
  for_each           = var.eks_configs[var.vpc_config.name]
  depends_on         = [module.vpc, aws_vpc_endpoint.ecr-api-endpoint, aws_vpc_endpoint.ecr-dkr-endpoint]
  source             = "./eks_target"
  azs                = var.azs
  eks_config         = var.eks_configs[var.vpc_config.name][each.key]
  global_maps        = var.global_maps
  global_strings     = var.global_strings
  nodegroup_configs  = var.nodegroup_configs[var.vpc_config.name][each.key]
  private_subnet_ids = module.networking.private_subnet_ids
  public_subnet_ids  = module.networking.public_subnet_ids
  region             = var.region
  shared_sg_id       = aws_security_group.vpce_shared_sg.id
  subnet_mapping     = var.subnet_mapping
  vpc_id             = module.vpc.vpc_id
  vpc_name           = each.key
}
