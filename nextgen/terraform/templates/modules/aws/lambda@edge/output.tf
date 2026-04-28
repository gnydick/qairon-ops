output "arn" {
  value = aws_lambda_function.lambda_function.arn
}

output "invoke_arn" {
  value = aws_lambda_function.lambda_function.invoke_arn
}

output "execution_role_arn" {
  value = aws_iam_role.iam_for_lambda.arn
}

output "execution_role_name" {
  value = aws_iam_role.iam_for_lambda.name
}

output "version" {
  value = aws_lambda_function.lambda_function.version
}