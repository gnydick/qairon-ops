data "aws_secretsmanager_secret_version" "dd_api_key" {
  secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["datadog_api_key"]
}


data template_file "datadog_config" {
  template = templatefile("datadog.yaml",
    {
      dd_api_key                = data.aws_secretsmanager_secret_version.dd_api_key.secret_string
      dd_app_key                = ""
      tags                      = yamlencode(local.q_tags)
      env                       = var.environment
      tag_cardinality           = "low"
      dogstatsd_tag_cardinality = "low"
      cloud_provider            = local.base[1]
      collect_ec2_tags          = "true"
    })
}

data template_file "datadog_yarn" {
  template = templatefile("datadog_agent_config/yarn.yaml",
    {
      tags         = local.dd_tags
      cluster_name = local.cluster_name
    })
}


resource "aws_s3_object" "datadog_config" {
  bucket  = data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name
  key     = format("%s/datadog.yaml", local.tenant_key)
  content = data.template_file.datadog_config.rendered
  tags_all = local.global_snake_tags
}

resource "aws_s3_object" "datadog_yarn_config" {
  bucket  = data.terraform_remote_state.shared.outputs.s3_runtime_bucket_name
  key     = format("%s/yarn.yaml", local.tenant_key)
  content = data.template_file.datadog_yarn.rendered
  tags_all = local.global_snake_tags
}

