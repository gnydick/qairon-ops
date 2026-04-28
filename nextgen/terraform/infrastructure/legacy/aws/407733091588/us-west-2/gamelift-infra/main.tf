module "gamelift" {
  source = "../../../../../../templates/patterns/aws/gamelift-infra"
  failed_prefix = var.failed_prefix
  global_maps = local.global_maps
  global_strings = local.global_strings
  loggroup_name = format("%s.%s.%s", var.application, var.stack, var.service)
  gameserver_dept = var.gameserver_dept
  gameserver_role = var.gameserver_role
  region = var.region
  spoke_role = data.terraform_remote_state.federationspoke.outputs.xaccount-gamelift-ci-spoke-role_name
  dd_api_key_resolver = format("%s:SecretString:::%s", data.terraform_remote_state.federationspoke.outputs.dd-api-key-arn, var.current_dd_api_key_version)
}
