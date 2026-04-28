output "user_pool_id" {
  value = aws_cognito_user_pool.pool.id
}

output "user_pool_client_id" {
  value = var.application_ready ? aws_cognito_user_pool_client.internal-portal[0].id : null
}

output "client_secrets" {
  value = aws_cognito_user_pool_client.internal-portal.*.client_secret
}