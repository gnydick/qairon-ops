locals {
  rt_bucket = var.runtime_bucket_name
}

resource "aws_iam_policy" "s3_emr_policy" {
  name_prefix = "S3-access-for-cluster"
  policy      = data.aws_iam_policy_document.s3_emr_policy_doc.json
}

resource "aws_iam_role_policy_attachment" "service-bootstrap" {
  role       = aws_iam_role.emr.name
  policy_arn = aws_iam_policy.s3_emr_policy.arn
}

resource "aws_iam_role_policy_attachment" "autoscale-bootstrap" {
  role       = aws_iam_role.ec2_autoscaling.name
  policy_arn = aws_iam_policy.s3_emr_policy.arn
}

resource "aws_iam_role_policy_attachment" "ec2-bootstrap" {
  role       = aws_iam_role.ec2.name
  policy_arn = aws_iam_policy.s3_emr_policy.arn
}


resource "aws_emr_cluster" "default" {

  depends_on = [
    aws_iam_role_policy_attachment.autoscale-bootstrap, aws_iam_role_policy_attachment.ec2-bootstrap,
    aws_iam_role_policy_attachment.service-bootstrap
  ]
  name          = var.cluster_name
  release_label = var.cluster_config["release_label"]

  applications                      = var.cluster_config["applications"]
  autoscaling_role                  = aws_iam_role.ec2_autoscaling.arn
  additional_info                   = var.cluster_config["additional_info"]
  termination_protection            = var.cluster_config["termination_protection"]
  keep_job_flow_alive_when_no_steps = var.cluster_config["keep_job_flow_alive_when_no_steps"]

  configurations_json = var.configurations_json

  log_uri = format("s3n://%s", var.cluster_config.log_uri)

  service_role = aws_iam_role.emr.arn

  # https://docs.aws.amazon.com/emr/latest/ManagementGuide/emr-sg-specify.html
  ec2_attributes {
    emr_managed_master_security_group = var.cluster_config.managed_master_service_group
    emr_managed_slave_security_group  = var.cluster_config.managed_slave_service_group
    service_access_security_group     = var.cluster_config.managed_service_security_group
    instance_profile                  = aws_iam_instance_profile.ec2.arn
    subnet_id                         = var.ec2_attr_config["subnet_id"]
    key_name                          = var.ec2_attr_config["key_name"]
    additional_master_security_groups = join(",", var.ec2_attr_config["additional_master_security_groups"])
    additional_slave_security_groups  = join(",", var.ec2_attr_config["additional_slave_security_groups"])
  }


  step_concurrency_level = var.cluster_config["step_concurrency_level"]
  ebs_root_volume_size   = var.cluster_config["ebs_root_volume_size"]
  #  custom_ami_id                     = var.cluster_config["custom_ami_id"]
  visible_to_all_users   = var.cluster_config["visible_to_all_users"]



  core_instance_group {
    name           = format("%s-core-inst-grp", var.cluster_name)
    instance_type  = var.core_inst_config["instance_type"]
    instance_count = var.core_inst_config["instance_count"]

    ebs_config {
      size                 = var.core_ebs_configs.size
      type                 = var.core_ebs_configs.type
      iops                 = var.core_ebs_configs.iops
      throughput           = var.core_ebs_configs.throughput
      volumes_per_instance = var.core_ebs_configs.volumes_per_instance
    }

    autoscaling_policy = var.core_inst_config["autoscaling_policy"]
  }

  master_instance_group {
    name           = format("%s-master-inst-grp", var.cluster_name)
    instance_type  = var.master_inst_config["instance_type"]
    instance_count = var.master_inst_config["instance_count"]

    ebs_config {
      size                 = var.master_ebs_configs.size
      type                 = var.master_ebs_configs.type
      iops                 = var.master_ebs_configs.iops
      throughput           = var.master_ebs_configs.throughput
      volumes_per_instance = var.master_ebs_configs.volumes_per_instance
    }
  }

  scale_down_behavior = var.cluster_config["scale_down_behavior"]

  security_configuration = ""

  dynamic "bootstrap_action" {
    for_each = local.bootstrap_action
    content {
      path = bootstrap_action.value.path
      name = bootstrap_action.value.name
      args = bootstrap_action.value.args
    }
  }

  dynamic "kerberos_attributes" {
    for_each = var.kerberos_enabled ? [local.kerberos_attributes] : []

    content {
      ad_domain_join_password              = kerberos_attributes.value.ad_domain_join_password
      ad_domain_join_user                  = kerberos_attributes.value.ad_domain_join_user
      cross_realm_trust_principal_password = kerberos_attributes.value.cross_realm_trust_principal_password
      kdc_admin_password                   = kerberos_attributes.value.kdc_admin_password
      realm                                = kerberos_attributes.value.realm
    }
  }

  dynamic "step" {
    for_each = var.steps
    content {
      name              = step.value.name
      action_on_failure = step.value.action_on_failure
      hadoop_jar_step {
        jar        = step.value.hadoop_jar_step["jar"]
        main_class = lookup(step.value.hadoop_jar_step, "main_class", null)
        properties = lookup(step.value.hadoop_jar_step, "properties", null)
        args       = lookup(step.value.hadoop_jar_step, "args", null)
      }
    }
  }

  #  dynamic "auto_termination_policy" {
  #    for_each = var.auto_termination_idle_timeout != null ? [var.auto_termination_idle_timeout] : []
  #    content {
  #      idle_timeout = var.auto_termination_idle_timeout
  #    }
  #  }



  # configurations_json changes are ignored because of terraform bug. Configuration changes are applied via local.bootstrap_action.
  lifecycle {
    ignore_changes        = [kerberos_attributes, step, configurations_json]
    create_before_destroy = true
  }

}


