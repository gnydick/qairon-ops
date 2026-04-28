locals {
  module_default_tags = local.global_tags
}
data "aws_ami" "amzlinux-eks-ami" {

  owners = ["amazon"]
  most_recent = true

  filter {
    name = "name"
    values = ["amazon-eks-node-1.25-*"]
  }
}
