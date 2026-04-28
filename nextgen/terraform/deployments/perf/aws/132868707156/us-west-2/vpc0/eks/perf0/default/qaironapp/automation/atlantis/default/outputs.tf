output "certificate_arn" {
  value = aws_acm_certificate.atlantis-perf.arn
}

output "iam_role_name" {
  value = module.atlantis-pattern.iam_role_name
}

output "iam_role_arn" {
  value = module.atlantis-pattern.iam_role_arn
}

output "secrets" {
  value = module.atlantis-pattern.secrets
}
