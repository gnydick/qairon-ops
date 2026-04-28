module "cluster" {
  source              = "../../../../../../../../templates/modules/aws/eks"
  vpc_id              = var.vpc_id
  private_subnets_ids = var.private_subnet_ids["eks_cp"]
  eks_config          = var.eks_config
  global_maps         = var.global_maps
  global_strings      = var.global_strings
}

# allow eks_nodes to pull images from ECR privately
resource "aws_vpc_endpoint" "ecr-dkr-endpoint" {
  vpc_id              = var.vpc_id
  private_dns_enabled = true
  service_name        = "com.amazonaws.${var.region}.ecr.dkr"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [module.cluster.nodes_security_group_id]
  subnet_ids          = var.private_subnet_ids["eks_nodes"]
}

resource "aws_vpc_endpoint" "ecr-api-endpoint" {
  vpc_id              = var.vpc_id
  private_dns_enabled = true
  service_name        = "com.amazonaws.${var.region}.ecr.api"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [module.cluster.nodes_security_group_id]
  subnet_ids          = var.private_subnet_ids["eks_nodes"]
}
#