resource "aws_glue_job" "glue-job" {
  name     = format("%s-%s", var.jobset_name, var.job_name)
  role_arn = aws_iam_role.job_role.arn
  execution_property {
    max_concurrent_runs = 1
  }
  command {
    name            = var.glue_type
    script_location = format("s3://%s/%s/scripts/%s", var.jobset_bucket_names["scripts"], var.job_name, var.command)
    python_version  = "3"
  }

  default_arguments = var.default_arguments
  max_retries       = var.max_retries
  timeout           = var.timeout
  worker_type       = var.worker_type
  number_of_workers = var.number_of_workers
  glue_version      = var.glue_version
  execution_class   = var.execution_class
}
