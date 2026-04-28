output "iam-policy-doc" {
  value = data.local_file.iam-policy.content
}

output "role-arn" {
  value = module.aws-lb-cntrlr-sa.role_arn
}

output "role-name" {
  value = module.aws-lb-cntrlr-sa.role_name
}