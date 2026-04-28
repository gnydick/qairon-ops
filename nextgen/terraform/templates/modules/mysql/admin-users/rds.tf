
resource "mysql_database" "db-admin" {
  name = var.cur_dir
  lifecycle {
    create_before_destroy = true
  }

}

resource "mysql_user" "db-admin-users" {
  for_each = var.admin_users
  user               = each.key
  host               = "%"
  plaintext_password = random_password.db-admin-user-password.result

  lifecycle {
    create_before_destroy = true
  }
}

resource "random_password" "db-admin-user-password" {
  length = 256
  lifecycle {
    ignore_changes = [
      length
    ]
  }
}

resource "mysql_grant" "db-admin-user-grant" {
  for_each = var.admin_users
  user       = mysql_user.db-admin-users[each.key].user
  host       = "%"
  database   = mysql_database.db-admin.id
  privileges = [
    "SELECT", "INSERT", "UPDATE", "DELETE", "CREATE", "DROP", "REFERENCES", "INDEX", "ALTER",
    "CREATE TEMPORARY TABLES", "LOCK TABLES", "EXECUTE",
    "CREATE VIEW", "SHOW VIEW", "CREATE ROUTINE", "ALTER ROUTINE", "EVENT", "TRIGGER"
  ]
  lifecycle {
    create_before_destroy = true
  }
}

