#output "airflow_configuration_options" {
#  value = aws_mwaa_environment.mwaa-env.airflow_configuration_options
#}
#
#output "arn" {
#  value = aws_mwaa_environment.mwaa-env.arn
#}
#
#output "name" {
#  value = aws_mwaa_environment.mwaa-env.name
#}


output "bucket_arn" {
  value = module.source_bucket.bucket_arn
}

output "bucket_domain_name" {
  value = module.source_bucket.bucket_domain_name
}

output "bucket_name" {
  value = module.source_bucket.bucket_name
}

output "mwaa-sg-id" {
  value = aws_security_group.mwaa-sg.id
}

output "mwaa-sg-arn" {
  value = aws_security_group.mwaa-sg.arn
}

output "mwaa-execution-role-arn" {
  value = aws_iam_role.mwaa-execution.arn
}

output "mwaa-execution-role-name" {
  value = aws_iam_role.mwaa-execution.name
}