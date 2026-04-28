module "vpc" {
  source         = "../../../../../../../templates/modules/aws/vpc"
  vpc_config     = var.vpc_config
  global_maps    = var.global_maps
  global_strings = var.global_strings
}


//module "debug" {
//  source = "./debug"
//  priv_foos = module.networking.private_subnet_ids
//  global_maps = var.global_maps
//  global_strings = var.global_strings
//}



module "eks_targets" {
  for_each           = var.eks_configs[var.vpc_config.name]
  depends_on         = [module.vpc]
  source             = "./eks_target"
  eks_config         = var.eks_configs[var.vpc_config.name][each.key]
  azs                = var.azs
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.networking.public_subnet_ids
  private_subnet_ids = module.networking.private_subnet_ids
  nodegroup_configs  = var.nodegroup_configs[var.vpc_config.name][each.key]
  global_maps        = var.global_maps
  global_strings     = var.global_strings
  subnet_mapping     = var.subnet_mapping
  private_subnets    = var.private_subnets
  tfstate_region     = var.tfstate_region
  account_id         = var.account_id
  environment        = var.environment
  region             = var.region
  shared_sg_id       = aws_security_group.vpce_shared_sg.id
}