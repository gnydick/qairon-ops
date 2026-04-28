output "job_arn" {
  value = aws_glue_job.glue-job.arn
}

output "job_name" {
  value = aws_glue_job.glue-job.name
}

output "role_arn" {
  value = aws_iam_role.job_role.arn
}

output "role_name" {
  value = aws_iam_role.job_role.name
}
