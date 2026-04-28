module "master_inst" {
  source             = "./emr_cluster_instance_group"
  autoscaling_policy = ""
  ebs_configs        = local.master_ebs
  instance_count     = 0
  instance_type      = ""
  name               = ""
}

module "core_inst" {
  source             = "./emr_cluster_instance_group"
  autoscaling_policy = ""
  ebs_configs        = local.core_ebs
  instance_count     = 0
  instance_type      = ""
  name               = ""
}

module "task_inst" {
  source             = "./emr_cluster_instance_group"
  autoscaling_policy = ""
  ebs_configs        = local.task_ebs
  instance_count     = 0
  instance_type      = ""
  name               = ""
}


module "master_ebs" {
  source               = "./ebs_config"
  for_each             = var.master_ebs_configs
  iops                 = 0
  size                 = 0
  throughput           = 0
  type                 = ""
  volumes_per_instance = 0
}

module "core_ebs" {
  source               = "./ebs_config"
  for_each             = var.core_ebs_configs
  iops                 = 0
  size                 = 0
  throughput           = 0
  type                 = ""
  volumes_per_instance = 0
}

module "task_ebs" {
  source               = "./ebs_config"
  for_each             = var.task_ebs_configs
  iops                 = 0
  size                 = 0
  throughput           = 0
  type                 = ""
  volumes_per_instance = 0
}


resource "aws_emr_security_configuration" "sec-conf" {
  name = "di-trino-emr-sec-conf"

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
    "EnableInTransitEncryption": false,
    "EnableAtRestEncryption": true
  }
}
EOF
}

resource "aws_kms_key" "emr-kms-key" {
  description = format("emr kms key - %s", var.cluster_config.name)
}

resource "aws_kms_alias" "emr-kms-key-alias" {
  target_key_id = aws_kms_key.emr-kms-key.arn
  name_prefix   = format("alias/%s-", var.cluster_config.name)
}
