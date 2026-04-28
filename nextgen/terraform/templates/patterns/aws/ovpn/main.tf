locals {
  vpc_id = var.vpc_id
}

resource "aws_security_group" "ovpn-sg" {
  name_prefix = "ovpn-sg-"
  vpc_id = local.vpc_id
}

resource "aws_security_group_rule" "internet-to-vpn" {
  cidr_blocks = [ "0.0.0.0/0" ]
  protocol = "tcp"
  security_group_id = aws_security_group.ovpn-sg.id
  from_port = 31304
  to_port = 31304
  type = "ingress"

}

resource "aws_security_group_rule" "internet-to-instances" {
  protocol = "tcp"
  security_group_id = var.eks_node_sg_id
  from_port = 31304
  to_port = 31304
  type = "ingress"
  cidr_blocks = [ "0.0.0.0/0" ]
}


module "service_account" {
  source = "../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider = var.cluster_oidc_provider
  cluster_oidc_provider_arn = var.cluster_oidc_provider_arn
  role_name = "ovpn-default"
  sa = var.sa
}

