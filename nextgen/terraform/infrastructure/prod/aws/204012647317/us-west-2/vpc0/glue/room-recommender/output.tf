output "jobset_bucket_names" {
  value = module.stack.jobset_bucket_names
}

output "jobset_bucket_arns" {
  value = module.stack.jobset_bucket_arns
}


output "assume_role_policy_json" {
  value = data.aws_iam_policy_document.proxy-role-policy.json
}

output "proxy_role_name" {
  value = aws_iam_role.glue_proxy_role.name
}

output "proxy_role_arn" {
  value = aws_iam_role.glue_proxy_role.arn
}

output "stack_name" {
  value = module.stack.stack_name
}
