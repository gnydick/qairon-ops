locals {
  __vpc_name                    = local.paths[length(local.paths) - 3]
  vpc_id                        = data.terraform_remote_state.vpc.outputs.vpc_ids[local.__vpc_name]
  rds_subnet_ids                    = data.terraform_remote_state.vpc.outputs.private_subnet_ids[local.__vpc_name]["rds"]
  vpc_cidrs                     = data.terraform_remote_state.vpc.outputs.vpc_cidr[local.__vpc_name]
  root_db_password_secret_id    = data.terraform_remote_state.vpc.outputs.secrets[local.__vpc_name]["rds_root_password"]
  hive_admin_password_secret_id = data.terraform_remote_state.vpc.outputs.secrets[local.__vpc_name]["rds_hive_admin_password"]

  __private_subnet_cidrs = data.terraform_remote_state.vpc.outputs.private_subnet_cidrs
  __emr_cidrs            = local.__private_subnet_cidrs[local.__vpc_name]["emr"]
  __eks_cidrs            = local.__private_subnet_cidrs[local.__vpc_name]["eks_nodes"]
  __priv_alb_subnet_cidrs    = local.__private_subnet_cidrs[local.__vpc_name]["priv_alb"]
  emr_accessor_sg_ids = flatten(toset([
    for k, v in data.terraform_remote_state.vpc.outputs.eks_node_sg_ids[local.__vpc_name] : v
  ])) # sgs to access emr

  rds_accessor_sg_ids = flatten(toset([
    for k, v in data.terraform_remote_state.vpc.outputs.eks_node_sg_ids[local.__vpc_name] : v
  ])) # sgs to access rds

  rds_accessor_subnet_cidrs = toset(flatten([local.__emr_cidrs, local.__eks_cidrs]))
  priv_alb_cidrs = local.__priv_alb_subnet_cidrs
}


# dynamic path generation


data "aws_iam_roles" "power-users" {
  name_regex  = "AWSReservedSSO_AWSPowerUserAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

locals {
  resource_name_prefix = local.cur_dir
}

