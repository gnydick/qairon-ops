output "domain-identity-arn" {
  value = module.ops-email.domain-identity-arn
}

output "domain-identity-verf-token" {
  value = module.ops-email.domain-identity-verf-token
}

output "verified-dkim-domain" {
  value = module.ops-email.verified-dkim-domain
}