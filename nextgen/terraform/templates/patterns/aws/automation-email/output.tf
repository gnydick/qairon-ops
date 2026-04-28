output "domain-identity-arn" {
  value = aws_ses_domain_identity.domain-identity.arn
}


output "domain-identity-verf-token" {
  value = aws_ses_domain_identity.domain-identity.verification_token
}

output "verified-dkim-domain" {
  value = aws_ses_domain_dkim.domain-dkim.domain
}

output "domain-dkim-tokens" {
  value = aws_ses_domain_dkim.domain-dkim.dkim_tokens
}