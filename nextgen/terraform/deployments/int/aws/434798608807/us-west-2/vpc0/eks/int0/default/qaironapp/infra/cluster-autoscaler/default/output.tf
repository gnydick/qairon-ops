output "iam-policy-doc" {
  value = data.local_file.iam-policy.content
}

output "role-arn" {
  value = module.cluster-autoscaler-sa.role_arn
}

output "role-name" {
  value = module.cluster-autoscaler-sa.role_name
}