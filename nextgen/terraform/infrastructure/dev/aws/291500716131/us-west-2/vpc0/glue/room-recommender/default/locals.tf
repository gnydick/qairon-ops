data "aws_iam_roles" "power-users" {
  name_regex  = "AWSReservedSSO_AWSPowerUserAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

locals {
  jobset_name = slice(local.paths, length(local.paths)-2, length(local.paths)-0)[0]
}
