module "cluster" {
  source              = "../../../../../../../../templates/modules/aws/eks"
  vpc_id              = var.vpc_id
  private_subnets_ids = var.private_subnet_ids["eks_cp"]
  eks_config          = var.eks_config
  global_maps         = var.global_maps
  global_strings      = var.global_strings
}
