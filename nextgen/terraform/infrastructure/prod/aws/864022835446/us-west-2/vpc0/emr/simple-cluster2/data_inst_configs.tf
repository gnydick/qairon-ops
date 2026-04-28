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

  ec2_attr_config = {
    subnet_id                         = local.subnet_ids[0]
    key_name                          = local.key_name
    additional_master_security_groups = [data.terraform_remote_state.shared.outputs.additional_master_sg_id]
    additional_slave_security_groups  = [data.terraform_remote_state.shared.outputs.additional_slave_sg_id]
  }
}
