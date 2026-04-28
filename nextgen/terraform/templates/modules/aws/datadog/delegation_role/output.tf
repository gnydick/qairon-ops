output "role_arn" {
  value = aws_iam_role.datadog_aws_integration.arn
}

output "role_name" {
  value = aws_iam_role.datadog_aws_integration.name
}