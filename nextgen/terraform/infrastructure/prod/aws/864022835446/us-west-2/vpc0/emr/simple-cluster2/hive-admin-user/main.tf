
resource "mysql_user" "hive_admin" {
  user               = var.username
  host               = "%"
  plaintext_password = data.aws_secretsmanager_secret_version.hive_admin_password.secret_string
}

resource "mysql_grant" "hive_admin" {
  depends_on = [mysql_user.hive_admin]
  user       = mysql_user.hive_admin.user
  host       = mysql_user.hive_admin.host
  database   = "hive"
  privileges = ["ALL"]
  grant      = true
}

