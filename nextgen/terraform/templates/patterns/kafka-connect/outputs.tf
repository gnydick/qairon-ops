output "secrets" {
  value = module.service-account-secrets.secrets
}

output "role_arn" {
  value = module.service-account.role_arn
}

output "role_name" {
  value = module.service-account.role_name
}