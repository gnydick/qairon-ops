data "aws_iam_roles" "power-users" {
  name_regex = "AWSReservedSSO_AWSPowerUserAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

data "aws_ami" "amzlinux-eks-ami" {

  owners = ["amazon"]
  most_recent = true

  filter {
    name = "name"
    values = ["amazon-eks-node-1.28-*"]
  }
}
