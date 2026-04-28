

provider "mysql" {
  ##
  ## endpoint has local address because ghost-proxy used for reaching this rds instance
  ##
  ## kubectl command:
  ## kubectl -n qairon-automation port-forward ghost-proxy-user-rds-qairondev-68748cc4d7-gswz2 3306:3306
  ## where ghost-proxy-user-rds-qairondev-68748cc4d7-gswz2 - it is pod name
  ##
  endpoint = "127.0.0.1:3306"
  username = var.root_db_user
  password = data.aws_secretsmanager_secret_version.rds_root_password.secret_string
}

resource "random_password" "password" {
  for_each = var.admin_user_names
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

module "admin_passwords" {
  for_each = var.admin_user_names
  source = "../sm_secret_with_password"
  secret_nickname = each.key
  password = random_password.password[each.key].result
}

resource "mysql_user" "user_admin" {
  for_each = var.admin_user_names
  user               = each.key
  host               = "%"
  plaintext_password = random_password.password[each.key].result
}

resource "mysql_grant" "user_admin" {
  for_each = var.admin_user_names
  user       = mysql_user.user_admin[each.key].user
  host       = mysql_user.user_admin[each.key].host
  database   = "*"
  privileges = [
    "SELECT", "INSERT", "UPDATE", "DELETE", "CREATE", "DROP", "RELOAD", "PROCESS", "REFERENCES", "INDEX", "ALTER",
    "SHOW DATABASES", "CREATE TEMPORARY TABLES", "LOCK TABLES", "EXECUTE", "REPLICATION SLAVE", "REPLICATION CLIENT",
    "CREATE VIEW", "SHOW VIEW", "CREATE ROUTINE", "ALTER ROUTINE", "CREATE USER", "EVENT", "TRIGGER"
  ]
  grant = true
}