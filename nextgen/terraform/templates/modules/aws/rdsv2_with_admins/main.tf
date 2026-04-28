locals {
  db_parameter_group = var.custom_db_parameter_group ? aws_db_parameter_group.db_parameter_group.name : var.default_parameter_group
}
################################################################################
# DB Security Group
################################################################################
resource "aws_security_group" "rds" {
  name_prefix = format("%s-", var.name_prefix)
  description = format("%s security group", var.name_prefix)
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    "Prefix" = var.name_prefix
  }
}

resource "aws_security_group_rule" "ingress" {
  for_each = var.accessor_sg_ids
  from_port                = var.port
  to_port                  = var.port
  protocol                 = "tcp"
  security_group_id        = aws_security_group.rds.id
  source_security_group_id = each.key
  type                     = "ingress"

  lifecycle {
    create_before_destroy = true
  }

}

################################################################################
# DB Subnet Group
################################################################################
resource "aws_db_subnet_group" "subnet_group" {

  name_prefix = format("%s-", var.name_prefix)
  description = format("%s subnet group", var.name_prefix)
  subnet_ids  = var.subnet_ids

  tags = merge(
    var.tags,
    {
      "Prefix" = var.name_prefix
    },
  )
}
################################################################################
# DB Parameter Group
################################################################################
resource "aws_db_parameter_group" "db_parameter_group" {
  name_prefix = var.name_prefix
  description = format("%s parameter group", var.name_prefix)
  family      = var.db_parameters_family

  dynamic "parameter" {
    for_each = var.db_parameters_group
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = lookup(parameter.value, "apply_method", null)
    }
  }

  tags = merge(
    var.tags,
    {
      "Prefix" = var.name_prefix
    },
  )

  lifecycle {
    create_before_destroy = true
  }
}

################################################################################
# DB Instance
################################################################################
# Ref. https://docs.aws.amazon.com/general/latest/gr/aws-arns-and-namespaces.html#genref-aws-service-namespaces
data "aws_partition" "current" {}

resource "aws_db_instance" "this" {

  identifier_prefix = var.identifier_prefix

  engine            = var.engine
  engine_version    = var.engine_version
  instance_class    = var.instance_class
  allocated_storage = var.allocated_storage
  storage_type      = var.storage_type

  username                            = var.root_db_user
  password                            = data.aws_secretsmanager_secret_version.rds_root_password.secret_string
  port                                = var.port
  iam_database_authentication_enabled = var.iam_database_authentication_enabled

  vpc_security_group_ids = aws_security_group.rds.*.id
  db_subnet_group_name   = aws_db_subnet_group.subnet_group.id
  parameter_group_name   = local.db_parameter_group

  publicly_accessible = var.publicly_accessible

  allow_major_version_upgrade = var.allow_major_version_upgrade
  auto_minor_version_upgrade  = var.auto_minor_version_upgrade

  copy_tags_to_snapshot     = var.copy_tags_to_snapshot
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = "${var.final_snapshot_identifier_prefix}-${var.identifier_prefix}-${replace(timestamp(), ":", "-")}"

  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_enabled ? var.performance_insights_retention_period : null

  backup_retention_period = var.backup_retention_period
  backup_window           = var.backup_window
  max_allocated_storage   = var.max_allocated_storage

  deletion_protection      = var.deletion_protection
  delete_automated_backups = var.delete_automated_backups


  tags = merge(
    var.tags,
    {
      "Prefix" = format("%s", var.identifier_prefix),
      "Name" = var.name_db_instance
    },
  )

}
