locals {
  mwaa_variables = {
    environment = var.environment
    account     = data.aws_caller_identity.core-lib.account_id
    region      = var.region

    alert_email = var.alert_email
    info_email  = var.info_email
    sla_emails  = var.sla_emails

    data_bucket     = data.terraform_remote_state.shared-emr.outputs.s3_data_bucket_name
    sensors_bucket  = data.terraform_remote_state.shared-emr.outputs.s3_data_bucket_name
    spark_warehouse = "s3://${data.terraform_remote_state.shared-emr.outputs.s3_data_bucket_name}/${data.terraform_remote_state.metastore0.outputs.central_metastore_dir}/user/hive/warehouse"

    spark_eventlog = "s3://integration-imvu-streaming-logs/spark-k8s-logs/"

    artifactory_url      = var.artifactory_url
    aws_eks_url          = var.eks_url
    prometheus_url       = var.prometheus_url
    metastore_thrift_url = var.metastore_thrift_url
  }
  mwaa_requirements = {
    file_path = "${path.module}/configs/requirements.txt"
  }

  __airflow_configuration_options_json = jsondecode(file("${path.module}/airflow_config.json"))
  airflow_cfg                          = merge(tolist([
    for k, v in local.__airflow_configuration_options_json : {
      for k2, v2 in v : "${k}.${k2}" => v2
    }
  ])...)

  __vpc_name                    = local.paths[length(local.paths) - 3]


}


data "local_file" "startup-script" {
  filename = "./configs/startup.sh"
}

data "local_file" "requirements" {
  filename = "./configs/requirements.txt"
}
