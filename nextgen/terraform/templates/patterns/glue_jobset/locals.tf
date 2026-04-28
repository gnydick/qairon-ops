data "aws_iam_roles" "aws-administrator" {
  name_regex  = "AWSReservedSSO_AWSAdministratorAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

data "aws_iam_roles" "aws-power-user" {
  name_regex  = "AWSReservedSSO_AWSPowerUserAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

locals {
  buckets = toset([
    "data",
    "scripts",
    "logs"
  ])

  jobset_name_prefix = format("%s-%s", var.jobset_name, random_id.job-suffix.hex)

}
resource "random_id" "job-suffix" {
  byte_length = 4

}




