module "hive-admin-user" {
  source                        = "./hive-admin-user"
  username                      = data.terraform_remote_state.shared.outputs.rds_hive_username
  hive_admin_password_secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
  root_db_password_secret_id    = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
  rds_instance_root_username    = local.rds_instance_root_username
}

module "central-metastore" {
  depends_on                                = [module.hive-admin-user]
  source                                    = "../../../../../../../../templates/patterns/aws/hive-metastore"
  auto_termination_idle_timeout             = var.auto_termination_idle_timeout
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
  emr_shared_set                            = var.emr_shared_set
  kerberos_config                           = var.kerberos_config
  kerberos_enabled                          = var.kerberos_enabled
  kms_key_alias_name                        = aws_kms_alias.emr-kms-key-alias.name
  log_location                              = local.log_location
  master_ebs_configs                        = var.master_ebs_configs
  master_inst_config                        = local.master_inst_config
  runtime_bucket_name                       = data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name
  shared_key                                = local.shared_key
  steps                                     = var.steps
  task_ebs_configs                          = var.task_ebs_configs
  task_inst_config                          = local.task_inst_config
  tfstate_region                            = var.tfstate_region
  vpc_id                                    = local.vpc_id
  route53_zone_id                                   = data.terraform_remote_state.route53.outputs.private_hosted_zone_id
  additional_slave_sg_id                    = data.terraform_remote_state.shared.outputs.additional_slave_sg_id
  rds_hive_admin_password_secret_id         = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
  s3_warehouse_bucket_name                  = data.terraform_remote_state.shared.outputs.s3_warehouse_bucket_arn
  accessor_sgs                              = local.accessor_sg_ids
  accessor_subnets                          = local.accessor_subnet_cidrs
}


resource "aws_emr_security_configuration" "sec-conf" {
  name = format("hive-sec-conf-%s", local.cur_dir)

  configuration = <<EOF
{
  "EncryptionConfiguration": {
    "AtRestEncryptionConfiguration": {
      "S3EncryptionConfiguration": {
        "EncryptionMode": "SSE-S3"
      },
      "LocalDiskEncryptionConfiguration": {
        "EncryptionKeyProviderType": "AwsKms",
        "AwsKmsKey": "${aws_kms_alias.emr-kms-key-alias.name}"
      }
    },
    "EnableInTransitEncryption": true,
    "EnableAtRestEncryption": true
  }
}
EOF
}
resource "aws_s3_object" "runtime" {
  for_each = fileset("${path.cwd}/bootstrap/", "*")
  bucket   = data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name
  key      = format("%s/%s", local.tenant_key, each.key)
}

resource "aws_kms_key" "emr-kms-key" {
  description = "emr kms key"
}

resource "random_id" "kms_alias_random" {
  byte_length = 0
}

resource "aws_kms_alias" "emr-kms-key-alias" {
  target_key_id = aws_kms_key.emr-kms-key.arn
  name_prefix   = format("alias/%s-%s-%s", local.cur_dir, var.environment, var.dept)
}


