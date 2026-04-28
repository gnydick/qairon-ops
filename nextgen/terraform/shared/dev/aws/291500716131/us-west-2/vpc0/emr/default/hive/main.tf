module "rds" {
  source = "../../../../../../../../../templates/modules/aws/rdsv2"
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
  subnet_ids = var.subnet_ids
  tags = var.tags
  name_prefix = format("%s-hive" , var.emr_shared_set)
  vpc_id = var.vpc_id
  accessor_sg_ids = var.accessor_sg_ids
  root_db_user = var.rds_instance_root_username
  db_password_secret_id = var.db_password_secret_id
  custom_db_parameter_group = false
  default_parameter_group = ""
}


module "hive_admin_users" {
  depends_on = [module.rds]
  source = "../../../../../../../../../templates/modules/mysql/admin-users"
  account_id = var.account_id
  admin_users = coalesce(var.hive_admin_usernames,  [var.cur_dir])
  cur_dir = var.cur_dir
  environment = var.environment
  region = var.region
  shared_key = var.shared_key
  tfstate_region = var.tfstate_region
  vpc_name = var.vpc_name
  admin_password_secret_id = var.hive_admin_password_secret_id
  rds_root_user = module.rds.master_rds_user
  root_password_secret_id = var.rds_root_password_secret_id
}

module "s3_warehouse" {
  source        = "../../../../../../../../../templates/modules/aws/s3_bucket_no_acl"
  bucket_prefix = var.warehouse_data_bucket
  sse_algorithm = "AES256"
  tags          = {}
}
