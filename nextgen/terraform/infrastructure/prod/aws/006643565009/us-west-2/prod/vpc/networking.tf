#module "networking" {
#  source               = "../../../../../../../templates/modules/aws/modular_networking"
#  vpc_id               = module.vpc.vpc_id
#  public_subnet_cidrs  = var.public_subnets
#  private_subnet_cidrs = var.private_subnets
#  extra_tags           = var.k8s_tags
#  azs                  = var.azs
#  global_maps          = var.global_maps
#  global_strings       = var.global_strings
#  region               = var.region
#}
#
#resource "aws_security_group" "vpce_shared_sg" {
#  name_prefix = "eks-vpce-ecr-sg"
#  description = "Managed by Terraform"
#  vpc_id      = module.vpc.vpc_id
#}
#
#resource "aws_security_group_rule" "vpce_shared_sg_rule_ingress" {
#  from_port         = 443
#  to_port           = 443
#  protocol          = "-1"
#  description       = "Allow node to communicate with each other"
#  security_group_id = aws_security_group.vpce_shared_sg.id
#  cidr_blocks       = module.networking.private_subnet_cidrs["eks_nodes"]
#  type              = "ingress"
#}
#
#resource "aws_security_group_rule" "vpce_shared_sg_rule_egress" {
#  from_port         = 0
#  to_port           = 0
#  protocol          = "-1"
#  description       = "Allow nodes connect to outside world"
#  security_group_id = aws_security_group.vpce_shared_sg.id
#  cidr_blocks       = ["0.0.0.0/0"]
#  type              = "egress"
#}
#
## allow EKS clusters to pull images from ECR privately
#resource "aws_vpc_endpoint" "ecr-dkr-endpoint" {
#  vpc_id              = module.vpc.vpc_id
#  private_dns_enabled = true
#  service_name        = "com.amazonaws.${var.region}.ecr.dkr"
#  vpc_endpoint_type   = "Interface"
#  security_group_ids  = [aws_security_group.vpce_shared_sg.id]
#  subnet_ids          = module.networking.private_subnet_ids["eks_nodes"]
#}
#
#resource "aws_vpc_endpoint" "ecr-api-endpoint" {
#  vpc_id              = module.vpc.vpc_id
#  private_dns_enabled = true
#  service_name        = "com.amazonaws.${var.region}.ecr.api"
#  vpc_endpoint_type   = "Interface"
#  security_group_ids  = [aws_security_group.vpce_shared_sg.id]
#  subnet_ids          = module.networking.private_subnet_ids["eks_nodes"]
#}
#
#
#
