output "user_pool_client_id" {
  value = aws_cognito_user_pool_client.internal-portal.*.id
}

output "client_secret" {
  value     = aws_cognito_user_pool_client.internal-portal.*.client_secret
  sensitive = true
}