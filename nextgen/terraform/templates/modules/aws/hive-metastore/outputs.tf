
output "hive-user" {
  value     = mysql_user.hive-user.user
  sensitive = true
}

output "hive-user-password" {
  value     = random_password.hive-user-password.result
  sensitive = true
}

output "hive-user-username" {
  value     = mysql_user.hive-user.user
  sensitive = true
}


