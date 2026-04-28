locals {
  additional_role_arns = toset([
    element(
      tolist(data.aws_iam_roles.power-users.arns), 0
    )
  ])

}

### paths
locals {
  jobset = slice(local.paths, length(local.paths)-6, length(local.paths)-0)[0]
  service = slice(local.paths, length(local.paths)-2, length(local.paths)-1)[0]

}


locals {
  execution_class = "STANDARD"
  glue_version    = "4.0"

  max_retries               = 0
  number_of_workers         = 10
  timeout                   = 2880
  worker_type               = "G.8X"
  command                   = "main.py"
  bookmark_option           = "job-bookmark-disable"
  additional_python_modules = "pyspark==3.3.0,cramjam,dynamodb-json,fastparquet,lorem,py4j,simplejson,tzdata"
  glue_type                 = "glueetl"
  whl_files                 = ["room_recommender-release-py3-none-any.whl"]
  conf_files                = ["conf.ini"]
  job_name                  = "veteran"

  extra_py_files = join(",", formatlist("s3://%s/%s/%s", data.terraform_remote_state.room-recommender.outputs.jobset_bucket_names["scripts"], local.service, local.whl_files))
  extra_files    = join(",", formatlist("s3://%s/%s/scripts/%s", data.terraform_remote_state.room-recommender.outputs.jobset_bucket_names["scripts"], local.service, local.conf_files))

  default_arguments = {
    "--additional-python-modules" : local.additional_python_modules,
    "--enable-metrics" : true,
    "--enable-spark-ui" : true,
    "--enable-job-insights" : true,
    "--enable-continuous-cloudwatch-log" : true,
    "--job-bookmark-option" : local.bookmark_option,
    "--job-language" : "python",
    "--enable-auto-scaling" : true
    "--extra-py-files" : local.extra_py_files
    "--extra-files" : local.extra_files
  }
}
