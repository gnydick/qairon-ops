# dynamic path generation
locals {
  shared     = slice(local.paths, length(local.paths)-7, length(local.paths)-1)
  shared_key = format("shared/%s/%s", join("/", local.shared), var.emr_shared_set)
  tenant_key = format("%s/%s", local.shared_key, local.cur_dir)
}

locals {
  key_name = "prod-864-vpc0-emr"
  rds_instance_root_username = "root"
}

locals {
  task_inst_config = {
    instance_count     = 1
    instance_type      = "r4.2xlarge"
    name               = "task"
    autoscaling_policy = templatefile(format("%s/instance_configs/autoscaling_policies/task.json", path.cwd), local.config_vars.autoscaling_vars.task)
  }

  core_inst_config = {
    instance_count     = 3
    instance_type      = "r4.2xlarge"
    name               = "core"
    autoscaling_policy = templatefile(format("%s/instance_configs/autoscaling_policies/core.json", path.cwd), local.config_vars.autoscaling_vars.core)
  }

  master_inst_config = {
    instance_count     = 3
    instance_type      = "m4.xlarge"
    name               = "master"
    autoscaling_policy = ""
  }
}

data "aws_secretsmanager_secret_version" "rds_hive_admin_password" {
  secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
}

data "aws_ami_ids" "hive" {
  owners = ["amazon"]
  name_regex = "emr-6_9_0-x86_64-.*[0-9]{1,}-Hive-[0-9]{1,}.*"

  sort_ascending = true
}

data "aws_ami_ids" "spark" {
  owners = ["amazon"]
  name_regex = "emr-6_9_0-x86_64-.*[0-9]{1,}-Spark-[0-9]{1,}.*"

  sort_ascending = true
}

data "aws_ami_ids" "hadoop_hive_spark" {
  owners = ["amazon"]
  name_regex = "emr-6_9_0-x86_64-.*[0-9]{1,}-Hadoop_Hive_Spark-[0-9]{1,}.*"

  sort_ascending = true
}

data "aws_ami_ids" "default" {
  owners = ["amazon"]
  name_regex = "emr-6_9_0-x86_64-.*[0-9]{1,}-default-[0-9]{1,}.*"

  sort_ascending = true
}


locals {
  log_location = format("%s/%s", data.terraform_remote_state.shared.outputs.s3_log_bucket_name, local.tenant_key)

  bootstrap_action = [
  ]

  accessor_sg_ids               = flatten(toset([
    for k, v in data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"] : v
  ])) # sgs to access rds
  accessor_subnet_cidrs         = flatten(toset([
    for k, v in data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["emr"] : v
  ])) # subnet_ids to access rds
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]

  cluster_config = {
    additional_info                   = ""
    applications                      = ["Hive"]
    availability_zones                = ["us-west-2a","us-west-2b"]
    cluster_name                      = local.cur_dir
    custom_ami_id                     = data.aws_ami_ids.default.id
    ebs_root_volume_size              = 30
    keep_job_flow_alive_when_no_steps = "true"
    key_name                          = local.key_name
    master_allowed_cidr_blocks        = data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["emr"]
    master_allowed_security_groups    = flatten([data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["prod0"]])
    release_label                     = "emr-6.9.0"
    scale_down_behavior               = "TERMINATE_AT_TASK_COMPLETION"
    slave_allowed_cidr_blocks         = data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["emr"]
    slave_allowed_security_groups     = flatten([data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["prod0"]])
    step_concurrency_level            = 1
    subnet_id                         = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["emr"][var.az_index]
    termination_protection            = "false"
    visible_to_all_users              = "true"
  }



  ec2_attr_config = {
    subnet_id                         = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["emr"][var.az_index]
    key_name                          = local.key_name
    additional_master_security_groups = [data.terraform_remote_state.shared.outputs.additional_master_sg_id]
    additional_slave_security_groups  = [data.terraform_remote_state.shared.outputs.additional_slave_sg_id]
  }

}

locals {
  config_vars = {
    Hive = {
      metastore_endpoint = data.terraform_remote_state.shared.outputs.db_instance_endpoint[0]
      metastore_username = data.terraform_remote_state.shared.outputs.rds_hive_username
      metastore_password = data.aws_secretsmanager_secret_version.rds_hive_admin_password.secret_string
      warehouse_location = "s3://${data.terraform_remote_state.shared.outputs.s3_warehouse_bucket_name}/warehouse/${local.tenant_key}"
    }
    autoscaling_vars = {
      task = {},
      core = {},
      master = {}
    }

  }



  configuration_json = jsonencode(flatten(jsondecode(jsonencode(coalesce([
    for app in local.cluster_config.applications :
    jsondecode(templatefile(format("%s/classifications/%s.json", path.cwd, app), local.config_vars[app]))
  ])))))

}
