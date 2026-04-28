data "aws_secretsmanager_secret_version" "rds_hive_admin_password" {
  secret_id = var.rds_hive_admin_password_secret_id
}
