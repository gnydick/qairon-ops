data "aws_ami" "amzlinux-eks-ami" {

  owners      = ["amazon"]
  most_recent = true

  filter {
    name   = "name"
    values = ["amazon-eks-node-1.26-*"]
  }
}

locals {
  game_server_group_name = var.game_server_group_name
  sg_ids = var.vpc_security_group_ids
}