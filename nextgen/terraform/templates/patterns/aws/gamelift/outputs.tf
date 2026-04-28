output "dd_api_key_secret_id" {
  value = aws_secretsmanager_secret.dd-api-key.id
}

output "templ" {
  value = module.datadog_forwarder.templ
}



output "stack-template-rendered" {
  value = module.datadog_forwarder.stack-template-rendered
}