data "template_file" "kinesis_log_streamer_json" {
  template = file(format("%s/kinesis-logs-cloudformation-template.json", path.module))
  vars = {
    tags = var.tags
    log_tags = var.log_tags
    log_source = replace(var.log_source,"/[^-a-zA-Z0-9]/", "-")
    datadog_api_key_ref = "{{resolve:secretsmanager:${var.secret_id}:SecretString}}"
  }
}

resource "aws_cloudformation_stack" "kinesis-log-streamer" {
  template_body = data.template_file.kinesis_log_streamer_json.rendered
  name = replace(format("kin-log-stream-%s", var.log_source), "/[^-a-zA-Z0-9]/", "-")
  capabilities = [
    "CAPABILITY_IAM",
    "CAPABILITY_AUTO_EXPAND"]
  parameters = {
    FailedLogDeliveryPrefix = replace(format("%s-%s", var.failed_prefix, var.log_source), "/[^-a-zA-Z0-9]/", "-")
    DatadogHttpEndpointUrl = "https://aws-kinesis-http-intake.logs.datadoghq.com/v1/input"
  }

}


output "templ" {
  value = data.template_file.kinesis_log_streamer_json.rendered
}


resource "aws_cloudwatch_log_subscription_filter" "log-streamer" {
  depends_on = [ aws_cloudformation_stack.kinesis-log-streamer ]
  for_each = var.log_groups
  destination_arn = aws_cloudformation_stack.kinesis-log-streamer.outputs.DatadogDeliveryStreamARN
  filter_pattern = ""
  log_group_name = each.key
  name = format("%s.%s", var.global_strings.regional_prefix, var.log_source)
  role_arn = aws_cloudformation_stack.kinesis-log-streamer.outputs.CloudWatchLogsRoleARN

}
