# dynamic path generation
locals {
  shared     = slice(local.paths, length(local.paths)-7, length(local.paths)-1)
  shared_key = format("shared/%s/%s", join("/", local.shared), local.cur_dir) # this is special because this emr is the shared emr, normally not cur_dir
  tenant_key = format("%s/%s", local.shared_key, local.cur_dir)
}

locals {
  subnet_ids     = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["emr"]
  hosted_zone_id = data.terraform_remote_state.route53.outputs.private_hosted_zone_id
}

locals {
  referenced_primary_additional_sgs = tolist(
    [for k, v in data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"] : v]
  )

  referenced_secondary_additional_sgs = tolist(
    [for k, v in data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"] : v]
  )

  referenced_primary_additional_subnets = tolist(
    [
      tolist(data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["mwaa"]),
      tolist(data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["rds"])
    ]
  )
  referenced_secondary_additional_subnets = tolist(
    [
      tolist(data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["mwaa"]),
      tolist(data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["rds"])
    ]
  )
}

locals {
  key_name                   = "prod-864-vpc0-emr"
  rds_instance_root_username = "root"
}

data "aws_secretsmanager_secret_version" "rds_hive_admin_password" {
  secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
}

data "aws_ami_ids" "hive" {
  owners     = ["amazon"]
  name_regex = "emr-6_9_0-x86_64-.*[0-9]{1,}-Hive-[0-9]{1,}.*"

  sort_ascending = true
}

data "aws_ami_ids" "spark" {
  owners     = ["amazon"]
  name_regex = "emr-6_9_0-x86_64-.*[0-9]{1,}-Spark-[0-9]{1,}.*"

  sort_ascending = true
}

data "aws_ami_ids" "hadoop_hive_spark" {
  owners     = ["amazon"]
  name_regex = "emr-6_9_0-x86_64-.*[0-9]{1,}-Hadoop_Hive_Spark-[0-9]{1,}.*"

  sort_ascending = true
}

data "aws_ami_ids" "default" {
  owners     = ["amazon"]
  name_regex = "emr-6_9_0-x86_64-.*[0-9]{1,}-default-[0-9]{1,}.*"

  sort_ascending = true
}

locals {
  shared_emr_log_bucket = data.terraform_remote_state.shared.outputs.s3_log_bucket_name
}

locals {
  prim_add_sg_ids   = [for sg in aws_security_group.primary_additional_sg : sg.id]
  second_add_sg_ids = [for sg in aws_security_group.secondary_additional_sg : sg.id]

  prim_group_lists = chunklist(flatten([for ref in local.prim_add_sg_ids :  [for real in local.referenced_primary_additional_sgs : [ref, real]]]),2)
  second_group_lists = chunklist(flatten([for ref in local.second_add_sg_ids :  [for real in local.referenced_secondary_additional_sgs : [ref, real]]]),2)

  prim_cidr_lists = chunklist(flatten([for ref in local.prim_add_sg_ids :  [for real in local.referenced_primary_additional_subnets : [ref, real]]]),2)
  second_cidr_lists = chunklist(flatten([for ref in local.prim_add_sg_ids :  [for real in local.referenced_secondary_additional_subnets : [ref, real]]]),2)
#
#  foo=["one", "two", "three"]
#  bar=["a", "b", "c"]
#
#  baz = chunklist(flatten([for ref in local.foo :  [for real in local.bar : [ref, real]]]),2)

}



