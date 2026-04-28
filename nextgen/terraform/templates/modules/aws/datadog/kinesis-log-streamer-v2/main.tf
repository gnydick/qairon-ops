data "template_file" "kinesis_log_streamer_json" {
  template = file(format("%s/kinesis-logs-cloudformation-template.json", path.module))
  vars = {
    tags = var.tags
    log_tags = var.log_tags
    log_source = replace(var.log_source,"/[^-a-zA-Z0-9]/", "-")
    datadog_api_key_ref = format("{{resolve:secretsmanager:%s}}", var.secret_resolver)
  }
}

resource "aws_cloudformation_stack" "kinesis-log-streamer" {
  template_body = data.template_file.kinesis_log_streamer_json.rendered
  name = replace(format("kin-log-stream-%s", var.log_source), "/[^-a-zA-Z0-9]/", "-")
  capabilities = [
    "CAPABILITY_IAM",
    "CAPABILITY_AUTO_EXPAND"]
  parameters = {
    FailedLogDeliveryPrefix = replace(format("kin-log-stream-%s", var.log_source), "/[^-a-zA-Z0-9]/", "-")
    DatadogHttpEndpointUrl = "https://aws-kinesis-http-intake.logs.datadoghq.com/v1/input"
  }

}


output "templ" {
  value = data.template_file.kinesis_log_streamer_json.rendered
}
