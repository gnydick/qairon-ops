locals {
  route_keys = [
    "GET /job/{folder_name}/job/{job_name}/{build_number}/logText/{proxy+}",
    "GET /job/{job_name}/{build_number}/logText/{proxy+}",
    "POST /job/{folder_name}/job/{job_name}/build",
    "POST /job/{folder_name}/job/{job_name}/buildWithParameters",
    "POST /job/{job_name}/build",
    "POST /job/{job_name}/buildWithParameters"
  ]
}
