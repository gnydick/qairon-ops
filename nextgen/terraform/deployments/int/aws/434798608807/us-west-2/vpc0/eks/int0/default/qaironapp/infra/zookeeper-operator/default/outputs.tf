output "external_dns_role_arn" {
  value = module.external-dns-sa.role_arn
}

output "external_dns_role_name" {
  value = module.external-dns-sa.role_name
}

output "service_account" {
  value = var.sa
}