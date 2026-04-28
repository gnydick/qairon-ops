output "secrets" {

  value = tomap({
  for secret_nickname, secret in aws_secretsmanager_secret.service-secrets : secret_nickname => secret.id
  })
}

