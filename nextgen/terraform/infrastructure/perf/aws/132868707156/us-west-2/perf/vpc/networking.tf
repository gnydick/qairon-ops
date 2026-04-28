module "networking" {
  source               = "../../../../../../../templates/modules/aws/modular_networking"
  vpc_id               = module.vpc.vpc_id
  public_subnet_cidrs  = var.public_subnets
  private_subnet_cidrs = var.private_subnets
  extra_tags           = var.k8s_tags
  azs                  = var.azs
  global_maps          = var.global_maps
  global_strings       = var.global_strings
  region               = var.region
}

