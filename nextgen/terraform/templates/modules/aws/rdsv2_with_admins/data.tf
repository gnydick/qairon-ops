data "aws_secretsmanager_secret_version" "rds_root_password" {
  secret_id = var.db_password_secret_id
}