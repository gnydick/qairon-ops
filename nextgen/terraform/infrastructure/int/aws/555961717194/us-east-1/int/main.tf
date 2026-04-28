provider "aws" {
  region = var.provider_region
  default_tags {
    tags = local.global_tags
  }
}

module "vpcs" {
  for_each          = var.vpc_configs
  source            = "./vpc"
  vpc_config        = var.vpc_configs[each.key]
  global_maps       = local.global_maps
  global_strings    = local.global_strings

  azs               = var.azs
  public_subnets    = var.public_subnets[each.key]
  private_subnets   = var.private_subnets[each.key]
  extra_subnet_tags = var.extra_subnet_tags[each.key]
  vpc_admin_secrets = var.vpc_admin_secrets
  vpc_admin_role_arn = var.vpc_admin_role_arn
  region = var.region
}

