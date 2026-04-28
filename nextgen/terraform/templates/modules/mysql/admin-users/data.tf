data "aws_secretsmanager_secret_version" "admin_user_password" {
  secret_id = var.admin_password_secret_id
}

