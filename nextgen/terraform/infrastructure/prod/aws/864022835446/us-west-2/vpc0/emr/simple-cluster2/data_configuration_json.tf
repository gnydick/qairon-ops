locals {
  configuration_json = jsonencode(flatten(jsondecode(jsonencode(coalesce([
    for app in local.cluster_config.applications :
    jsondecode(templatefile(format("%s/classifications/%s.json", path.cwd, app), local.config_vars[app]))
  ])))))


  config_vars = {
    Hive = {
      metastore_endpoint = data.terraform_remote_state.shared.outputs.db_instance_endpoint[0]
      metastore_username = data.terraform_remote_state.shared.outputs.rds_hive_username
      metastore_password = data.aws_secretsmanager_secret_version.rds_hive_admin_password.secret_string
      warehouse_location = "s3://${data.terraform_remote_state.shared.outputs.s3_warehouse_bucket_name}/warehouse/${local.tenant_key}"
    }
    autoscaling_vars = {
      task = {},
      core = {},
      master = {}
    }
  }



}
