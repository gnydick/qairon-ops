

#module "hive-admin" {
#  source                        = "./hive-admin-user"
#  username                      = data.terraform_remote_state.shared.outputs.rds_hive_username
#  hive_admin_password_secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
#  root_db_password_secret_id    = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
#  rds_instance_root_username    = local.rds_instance_root_username
#}

resource "aws_security_group" "managed_primary" {
  name_prefix = format("primary-managed-%s", local.cur_dir)
  vpc_id      = local.vpc_id
  lifecycle {
    ignore_changes = [ingress, egress]
  }
}


module "cluster" {
  source                                    = "../../../../../../../../templates/modules/aws/emr_clusterv2"
  add_primary_sgs                           = local.prim_add_sg_ids
  add_secondary_sgs                         = local.second_add_sg_ids
  auto_termination_idle_timeout             = var.auto_termination_idle_timeout
  aws_partition                             = data.aws_partition.current.partition
  bootstrap_action                          = local.bootstrap_action
  cluster_config                            = local.cluster_config
  cluster_name                              = local.cur_dir
  configurations_json                       = local.configuration_json
  core_ebs_configs                          = var.core_ebs_configs
  core_inst_config                          = local.core_inst_config
  ec2_attr_config                           = local.ec2_attr_config
  ec2_autoscaling_role_permissions_boundary = var.ec2_autoscaling_role_permissions_boundary
  ec2_role_permissions_boundary             = var.ec2_role_permissions_boundary
  emr_role_permissions_boundary             = var.emr_role_permissions_boundary
  emr_shared_set                            = local.cur_dir
  kerberos_config                           = var.kerberos_config
  kerberos_enabled                          = var.kerberos_enabled
  kms_key_alias_name                        = aws_kms_alias.emr-kms-key-alias.name
  master_ebs_configs                        = var.master_ebs_configs
  master_inst_config                        = local.master_inst_config
  runtime_bucket_name                       = data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name
  shared_key                                = local.shared_key
  steps                                     = local.steps
  task_ebs_configs                          = var.task_ebs_configs
  task_inst_config                          = local.task_inst_config
  tfstate_region                            = var.tfstate_region
  vpc_id                                    = local.vpc_id
  hosted_zone_id                            = local.hosted_zone_id
  primary_managed_sg_id                     = aws_security_group.managed_primary.id
  secondary_managed_sg_id                   = aws_security_group.managed_secondary.id
  service_access_sg_id                      = aws_security_group.service_access.id
  account_id                                = data.aws_caller_identity.current.account_id
}

