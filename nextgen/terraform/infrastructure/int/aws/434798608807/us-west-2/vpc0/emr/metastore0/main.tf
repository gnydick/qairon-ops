module "hive-admin-user" {

  source                        = "./hive-admin-user"
  username                      = data.terraform_remote_state.shared.outputs.rds_hive_username
  hive_admin_password_secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
  root_db_password_secret_id    = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
  rds_instance_root_username    = local.rds_instance_root_username
}

module "hive-metastore" {
  source = "../../../../../../../../templates/modules/aws/hive-metastore"
  cluster_name = local.cluster_name
  rds_hive_admin_password_secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
}

module "central-metastore" {
  depends_on = [aws_s3_object.datadog_config, aws_s3_object.runtime, aws_s3_object.datadog_yarn_config, module.hive-admin-user]
  source     = "../../../../../../../../templates/modules/aws/emr_cluster_perm"
  tags = local.q_tags

  remote-statev2-route53 = data.terraform_remote_state.route53.outputs
  remote-statev2-shared  = data.terraform_remote_state.shared.outputs
  remote-statev2-vpc     = data.terraform_remote_state.vpc.outputs

  task_inst_config    = local.task_inst_config
  master_inst_config  = local.master_inst_config
  shared_key          = local.shared_key
  bootstrap_actions   = local.bootstrap_actions
  cluster_config      = local.cluster_config
  cluster_name        = local.cluster_name
  configurations_json = local.configuration_json
  core_inst_config    = local.core_inst_config
  ec2_attr_config     = local.ec2_attr_config

  core_ebs_configs                          = var.core_ebs_configs
  auto_termination_idle_timeout             = var.auto_termination_idle_timeout
  ec2_autoscaling_role_permissions_boundary = var.ec2_autoscaling_role_permissions_boundary
  ec2_role_permissions_boundary             = var.ec2_role_permissions_boundary
  emr_role_permissions_boundary             = var.emr_role_permissions_boundary
  kerberos_config                           = var.kerberos_config
  kerberos_enabled                          = var.kerberos_enabled
  master_ebs_configs                        = var.master_ebs_configs
  steps                                     = local.steps
  task_ebs_configs                          = var.task_ebs_configs
  tfstate_region                            = var.tfstate_region
  private_zone_id                           = data.terraform_remote_state.route53.outputs.private_hosted_zone_ids["int.de.imvu.gen2.ops.tl."]


}

resource "aws_kms_key" "emr-kms-key" {
  description = "emr kms key"
}

resource "aws_kms_alias" "emr-kms-key-alias" {
  target_key_id = aws_kms_key.emr-kms-key.arn
  name_prefix   = format("alias/%s", local.cur_dir)
}


resource "aws_s3_object" "runtime" {
  for_each = fileset("${path.cwd}/bootstrap/", "*")
  bucket   = data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name
  key      = format("%s/%s", local.tenant_key, each.key)
  content  = templatefile(format("bootstrap/%s", each.key), local.bootstrap_vars[each.key])
  tags_all = local.global_snake_tags
}
