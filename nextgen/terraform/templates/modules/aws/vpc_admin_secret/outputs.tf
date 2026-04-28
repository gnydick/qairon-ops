output "secrets" {
  value = tomap({
  for secret_nickname, secret in aws_secretsmanager_secret.vpc_admin_secret : secret_nickname => secret.id
  })
}

