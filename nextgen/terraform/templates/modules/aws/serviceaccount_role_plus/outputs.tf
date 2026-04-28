output "role_arn" {
  value = aws_iam_role.sa.arn
}

output "role_name" {
  value = aws_iam_role.sa.name
}

output "role_unique_id" {
  value = aws_iam_role.sa.unique_id
}

output "role_path" {
  value = aws_iam_role.sa.path
}