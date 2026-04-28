locals {
  subnet_ids                    = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["rds"]
  vpc_cidrs                     = data.terraform_remote_state.vpc.outputs.vpc_cidr["vpc0"]
  root_db_password_secret_id    = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
  hive_admin_password_secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
  accessor_sg_ids               = flatten(toset([
    for k, v in data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"] : v
  ])) # sgs to access rds
  accessor_subnet_cidrs         = flatten(toset([
    for k, v in data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["emr"] : v
  ])) # subnet_ids to access rds
}
# dynamic path generation


data "aws_iam_roles" "power-users" {
  name_regex  = "AWSReservedSSO_AWSPowerUserAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}
