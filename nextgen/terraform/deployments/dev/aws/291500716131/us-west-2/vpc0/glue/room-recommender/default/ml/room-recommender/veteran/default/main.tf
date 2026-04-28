module "job" {
  source = "../../../../../../../../../../../../../templates/modules/aws/pyspark-job"
  bookmark_option = local.bookmark_option
  command = local.command
  execution_class = local.execution_class
  glue_version = local.glue_version
  job_name = local.service
  max_retries = local.max_retries
  number_of_workers = local.number_of_workers
  timeout = local.timeout
  worker_type = local.worker_type
  jobset_name = local.jobset
  glue_type = local.glue_type
  default_arguments = local.default_arguments
  jobset_bucket_arns = data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns
  jobset_bucket_names = data.terraform_remote_state.room-recommender.outputs.jobset_bucket_names
  conf_files = local.conf_files
  extra_py_files = local.whl_files
  account_id = data.aws_caller_identity.core-lib.account_id
  region = var.region
  additional_role_arns = local.additional_role_arns
  proxy_role_arn = data.terraform_remote_state.room-recommender.outputs.proxy_role_arn
  proxy_role_name = data.terraform_remote_state.room-recommender.outputs.proxy_role_name
}

#resource "aws_glue_trigger" "veteran_trigger" {
#  name = "veteran_room_recommender"
#  type = "SCHEDULED"
#
#  schedule = "cron(30 04 * * ? *)"
#  actions {
#    job_name = module.job.job_name
#  }
#}
