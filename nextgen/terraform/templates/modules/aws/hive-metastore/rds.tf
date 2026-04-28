
resource "mysql_database" "hive" {
  name = var.cluster_name

}

resource "mysql_user" "hive-user" {
  user               = var.cluster_name
  host               = "%"
  plaintext_password = random_password.hive-user-password.result
}

resource "random_password" "hive-user-password" {
  length = 256
  lifecycle {
    ignore_changes = [
      length
    ]
  }
}

resource "mysql_grant" "hive-user-grant" {
  user       = mysql_user.hive-user.user
  host       = "%"
  database   = mysql_database.hive.id
  privileges = [
    "SELECT", "INSERT", "UPDATE", "DELETE", "CREATE", "DROP", "REFERENCES", "INDEX", "ALTER",
    "CREATE TEMPORARY TABLES", "LOCK TABLES", "EXECUTE",
    "CREATE VIEW", "SHOW VIEW", "CREATE ROUTINE", "ALTER ROUTINE", "EVENT", "TRIGGER"
  ]
}

