module "datadog_forwarder" {
  depends_on = [
    aws_cloudwatch_log_group.log_group
  ]
  source         = "../../../modules/aws/datadog/kinesis-log-streamer-v2"
  global_maps    = var.global_maps
  global_strings = var.global_strings
  tags           = jsonencode(local.heavy_tags)
  log_tags       = jsonencode(local.log_tags)
  log_source     = var.loggroup_name
  secret_resolver = var.dd_api_key_resolver
}

resource "aws_cloudwatch_log_group" "log_group" {
  for_each          = local.log_group_names
  name              = each.key
  retention_in_days = 90
}

resource "aws_cloudwatch_log_subscription_filter" "log-streamer" {
  depends_on = [ module.datadog_forwarder ]
  destination_arn = module.datadog_forwarder.datadog_delivery_stream_arn
  filter_pattern = ""
  log_group_name = var.loggroup_name
  name = var.loggroup_name
  role_arn = module.datadog_forwarder.cloudwatch_role_arn
}

