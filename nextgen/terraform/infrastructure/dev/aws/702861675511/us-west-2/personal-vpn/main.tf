locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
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
  security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["dev0"]
  from_port = 31304
  to_port = 31304
  type = "ingress"
  cidr_blocks = [ "0.0.0.0/0" ]
}
