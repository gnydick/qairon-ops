# dynamic path generation
locals {
  shared     = slice(local.paths, length(local.paths)-7, length(local.paths)-1)
  shared_key = format("shared/%s/%s", join("/", local.shared), local.emr_shared_set)
  tenant_key = format("%s/%s", local.shared_key, local.cur_dir)
}
locals {
  dns_domain              = "int.de.imvu.gen2.ops.tl."
  cert_domain             = substr(local.dns_domain, 0, length(local.dns_domain)-1)
  emr_shared_set          = "default"
  q_deployment_target_bin = local.emr_shared_set
  central_metastore       = "metastore0"
}

locals {
  key_name                   = "int-434-vpc0-emr"
  rds_instance_root_username = "root"
}
data "aws_iam_roles" "power-users" {
  name_regex  = "AWSReservedSSO_AWSPowerUserAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}
data "aws_iam_roles" "aws-administrator" {
  name_regex  = "AWSReservedSSO_AWSAdministratorAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}
locals {
  task_inst_config = {
    instance_count     = 1
    instance_type      = "m4.xlarge"
    name               = "task"
    autoscaling_policy = templatefile(format("%s/instance_configs/autoscaling_policies/task.json", path.cwd), local.config_vars.autoscaling_vars.task)
    ebs_optimized      = false
  }

  core_inst_config = {
    instance_count     = 1
    instance_type      = "m4.xlarge"
    name               = "core"
    autoscaling_policy = templatefile(format("%s/instance_configs/autoscaling_policies/core.json", path.cwd), local.config_vars.autoscaling_vars.core)
    ebs_optimized      = false
  }

  master_inst_config = {
    instance_count     = 1
    instance_type      = "m4.xlarge"
    name               = "master"
    autoscaling_policy = ""
    ebs_optimized      = false
  }
}

data "aws_ami_ids" "amzn2-datadog" {
  owners         = [data.aws_caller_identity.current.account_id]
  name_regex     = "emr-6_9_0-x86_64-datadog-*"
  sort_ascending = false
}

locals {
  emr_version  = "6_9_0"
  cluster_name = local.cur_dir
  log_uri      = format("%s/%s/", data.terraform_remote_state.shared.outputs.s3_log_bucket_name, local.tenant_key)

  bootstrap_actions = [
    {
      path = format("s3://%s/%s/datadog.sh", data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name, local.tenant_key),
      name = "datadog_config",
      # do not join the args into one string
      args = [data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name, local.tenant_key]
    }
  ]

  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]

  cluster_config = {
    additional_info                   = ""
    applications                      = ["Hadoop", "Spark", "Ganglia", "Tez", "Hive"]
    availability_zones                = ["us-west-2a", "us-west-2b"]
    custom_ami_id                     = data.aws_ami_ids.amzn2-datadog.ids[0]
    ebs_root_volume_size              = 30
    keep_job_flow_alive_when_no_steps = "true"
    key_name                          = local.key_name
    log_uri                           = local.log_uri
    release_label                     = "emr-6.9.0"
    scale_down_behavior               = "TERMINATE_AT_TASK_COMPLETION"
    step_concurrency_level            = 1
    subnet_id                         = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["emr"][var.az_index]
    termination_protection            = "false"
    visible_to_all_users              = "true"
    managed_service_security_group    = data.terraform_remote_state.shared.outputs.emr_service_sg_id
    managed_master_service_group      = data.terraform_remote_state.shared.outputs.managed_master_sg_id
    managed_slave_service_group       = data.terraform_remote_state.shared.outputs.managed_slave_sg_id
  }



  ec2_attr_config = {
    additional_master_security_groups = data.terraform_remote_state.shared.outputs.additional_master_security_groups
    additional_slave_security_groups  = data.terraform_remote_state.shared.outputs.additional_slave_security_groups
    key_name                          = local.key_name
    subnet_id                         = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["emr"][var.az_index]
  }

}

locals {

  steps = [
    {
      name              = "Extract cluster config",
      action_on_failure = "CONTINUE",
      hadoop_jar_step   = {
        jar        = "s3://us-west-2.elasticmapreduce/libs/script-runner/script-runner.jar",
        main_class = null,
        properties = null,
        args       = [
          format("s3://%s/%s/extract_cluster_config.sh", data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name, local.tenant_key)
        ]
      }
    }
  ]


  config_vars = {
    Hive = {
      metastore_endpoint = data.terraform_remote_state.shared.outputs.db_instance_endpoint[0]
      metastore_username = data.terraform_remote_state.shared.outputs.rds_hive_username
      metastore_password = data.aws_secretsmanager_secret_version.rds_hive_admin_password.secret_string
      warehouse_location = "s3://${data.terraform_remote_state.shared.outputs.s3_data_bucket_name}/${local.tenant_key}/user/hive/warehouse"
      create_database    = "false"
    },
    Spark = {
      metastore_fqdn     = data.terraform_remote_state.metastore0.outputs.metastore_fqdn
      warehouse_location = "s3://${data.terraform_remote_state.shared.outputs.s3_data_bucket_name}/${data.terraform_remote_state.metastore0.outputs.central_metastore_dir}/user/hive/warehouse"
    },
    Hadoop = {
      metastore_fqdn = data.terraform_remote_state.metastore0.outputs.metastore_fqdn
    },
    Ganglia          = {},
    Tez              = {}
    autoscaling_vars = {
      task   = {},
      core   = {},
      master = {}
    }
  }

  configuration_json = jsonencode(flatten(jsondecode(jsonencode(coalesce([
    for app in local.cluster_config.applications :
    jsondecode(templatefile(format("%s/classifications/%s.json", path.cwd, app), local.config_vars[app]))
  ])))))

}


locals {
  hive2_jdbc_port         = 10000
  __vpc_name              = local.paths[length(local.paths) - 3]
  __private_subnet_cidrs  = data.terraform_remote_state.vpc.outputs.private_subnet_cidrs
  __emr_cidrs             = local.__private_subnet_cidrs[local.__vpc_name]["emr"]
  __eks_cidrs             = local.__private_subnet_cidrs[local.__vpc_name]["eks_nodes"]
  __priv_alb_subnet_cidrs = local.__private_subnet_cidrs[local.__vpc_name]["priv_alb"]
  priv_alb_subnet_ids     = data.terraform_remote_state.vpc.outputs.private_subnet_ids[local.__vpc_name]["priv_alb"]

  lb_accessor_subnet_cidrs = flatten([local.__eks_cidrs])
  lb_suffix                = "ui"
}

data "aws_secretsmanager_secret_version" "rds_hive_admin_password" {
  secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
}

locals {
  hive_vars = {
    metastore_endpoint = data.terraform_remote_state.shared.outputs.db_instance_endpoint[0]

    metastore_username = data.terraform_remote_state.shared.outputs.rds_hive_username
    metastore_password = data.aws_secretsmanager_secret_version.rds_hive_admin_password.secret_string
    warehouse_location = "s3://${data.terraform_remote_state.shared.outputs.s3_warehouse_bucket_name}/user/hive/warehouse"
  }

  bootstrap_vars = {
    "extract_cluster_config.sh" = {
      hive2_jdbc_port       = local.hive2_jdbc_port
      hive_warehouse_bucket = "${data.terraform_remote_state.shared.outputs.s3_data_bucket_name}/${data.terraform_remote_state.metastore0.outputs.central_metastore_dir}"
      runtime_bucket        = data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name
      tenant_key            = local.tenant_key
    },
    "datadog.sh" = {}
    "mrjob.sh"   = {
      tenant_key     = local.tenant_key
      runtime_bucket = data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name

    }
    "udfjar.sh" = {
      tenant_key     = local.tenant_key
      runtime_bucket = data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name
    }
  }
}
