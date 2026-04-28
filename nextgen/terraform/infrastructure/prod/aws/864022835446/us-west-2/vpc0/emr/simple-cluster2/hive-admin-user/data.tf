data "aws_secretsmanager_secret_version" "rds_root_password" {
  secret_id = var.root_db_password_secret_id
}


data "aws_secretsmanager_secret_version" "hive_admin_password" {
  secret_id = var.hive_admin_password_secret_id
}
