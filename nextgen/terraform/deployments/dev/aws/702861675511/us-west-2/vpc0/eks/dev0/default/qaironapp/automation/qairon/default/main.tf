locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

variable "admin_user_names" {
  default = ""
}


module "db" {
  source = "../../../../../../../../../../../../../templates/modules/aws/rdsv2"
  allocated_storage = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  allow_major_version_upgrade = var.allow_major_version_upgrade
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  backup_retention_period = var.backup_retention_period
  backup_window = var.backup_window
  copy_tags_to_snapshot = var.copy_tags_to_snapshot
  engine = var.engine
  engine_version = var.engine_version
  db_parameters_family = var.db_parameters_family
  db_parameters_group = var.db_parameters_group
  delete_automated_backups = var.delete_automated_backups
  deletion_protection = var.deletion_protection
  final_snapshot_identifier_prefix = var.final_snapshot_identifier_prefix
  iam_database_authentication_enabled = var.iam_database_authentication_enabled
  identifier_prefix = var.identifier_prefix
  instance_class = var.instance_class
  name_db_instance = var.name_db_instance
  performance_insights_enabled = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_retention_period
  port = var.port
  publicly_accessible = var.publicly_accessible
  skip_final_snapshot = var.skip_final_snapshot
  storage_type = var.storage_type
  subnet_ids = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["rds"]
  tags = merge(local.global_snake_tags, local.q_tags)
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  accessor_sg_ids = [data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["dev0"]]
  root_db_user = var.rds_instance_root_username
  db_password_secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
  custom_db_parameter_group = var.custom_db_parameter_group
  default_parameter_group = var.default_parameter_group
  multi_az = "false"
  subnet_cidrs = data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["rds"]
  subnet_group_name_prefix = "qairon"
}


