data "aws_iam_roles" "power-users" {
  name_regex  = "AWSReservedSSO_AWSPowerUserAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

