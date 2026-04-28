//TODO: split this module. Mysql provider cannot reach RDS instance before its creation. Creation of user and etc should happen outside.
module "s3_runtime_storage" {
  source        = "../../../../../../../../templates/modules/aws/s3_bucket_no_acl"
  bucket_prefix = format("emr-runtime-%s", data.aws_caller_identity.core-lib.account_id)
  sse_algorithm = "AES256"
  tags          = {}
}

module "s3_log_storage" {
  source        = "../../../../../../../../templates/modules/aws/s3_bucket_no_acl_no_logging"
  bucket_prefix = format("emr-logs-%s", data.aws_caller_identity.core-lib.account_id)
  sse_algorithm = "AES256"
  tags          = {}
}

module "s3_warehouse_data" {
  source        = "../../../../../../../../templates/modules/aws/s3_bucket_no_acl"
  bucket_prefix = format("warehouse-data-%s", data.aws_caller_identity.core-lib.account_id)
  sse_algorithm = "AES256"
  tags          = {}
}

module "hive" {
  source                                = "./hive"
  allocated_storage                     = var.allocated_storage
  allow_major_version_upgrade           = var.allow_major_version_upgrade
  auto_minor_version_upgrade            = var.auto_minor_version_upgrade
  backup_retention_period               = var.backup_retention_period
  backup_window                         = var.backup_window
  copy_tags_to_snapshot                 = var.copy_tags_to_snapshot
  db_parameters_family                  = var.db_parameters_family
  db_parameters_group                   = var.db_parameters_group
  delete_automated_backups              = var.delete_automated_backups
  deletion_protection                   = var.deletion_protection
  engine                                = var.engine
  engine_version                        = var.engine_version
  final_snapshot_identifier_prefix      = var.final_snapshot_identifier_prefix
  hive_admin_usernames                  = var.hive_admin_usernames
  iam_database_authentication_enabled   = var.iam_database_authentication_enabled
  identifier_prefix                     = var.identifier_prefix
  instance_class                        = var.instance_class
  max_allocated_storage                 = var.max_allocated_storage
  name_db_instance                      = var.name_db_instance
  name_prefix                           = var.name_prefix
  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_retention_period
  port                                  = var.port
  publicly_accessible                   = var.publicly_accessible
  rds_instance_root_username            = var.rds_instance_root_username
  skip_final_snapshot                   = var.skip_final_snapshot
  storage_type                          = var.storage_type
  tags                                  = var.tags
  username                              = var.username
  accessor_sg_ids                       = coalesce([
    aws_security_group.additional_master_sg.id, aws_security_group.additional_slave_sg.id
  ], data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["dev0"])


  subnet_ids                    = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["rds"]
  vpc_cidrs                     = data.terraform_remote_state.vpc.outputs.vpc_cidr["vpc0"]
  vpc_id                        = local.vpc_id
  db_password_secret_id         = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
  hive_admin_password_secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_hive_admin_password"]
  warehouse_data_bucket         = module.s3_warehouse_data.bucket_name
  account_id                    = data.aws_caller_identity.core-lib.account_id
  cur_dir                       = local.cur_dir
  environment                   = var.environment
  region                        = var.region
  shared_key                    = local.shared_key
  tfstate_region                = var.tfstate_region
  vpc_name                      = "vpc0"
  emr_shared_set                = local.cur_dir
  rds_root_password_secret_id   = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
}


resource "aws_security_group" "additional_master_sg" {
  vpc_id = local.vpc_id
  tags   = {
    Name : "additional_master_sg"
  }
}
resource "aws_security_group" "additional_slave_sg" {
  vpc_id = local.vpc_id
  tags   = {
    Name : "additional_slave_sg"
  }
}

resource "aws_security_group_rule" "master-mysql-in" {
  source_security_group_id = aws_security_group.additional_master_sg.id
  from_port                = 3306
  protocol                 = "tcp"
  security_group_id        = aws_security_group.additional_master_sg.id
  to_port                  = 3306
  type                     = "ingress"
}

resource "aws_security_group_rule" "slave-mysql-in" {
  source_security_group_id = aws_security_group.additional_slave_sg.id
  from_port                = 3306
  protocol                 = "tcp"
  security_group_id        = aws_security_group.additional_slave_sg.id
  to_port                  = 3306
  type                     = "ingress"
}

