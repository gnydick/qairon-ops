output "stack-template-rendered" {
  value = data.template_file.kinesis_log_streamer_json.rendered
}

output "datadog_delivery_stream_arn" {
  value = aws_cloudformation_stack.kinesis-log-streamer.outputs.DatadogDeliveryStreamARN
}

output "cloudwatch_role_arn" {
  value = aws_cloudformation_stack.kinesis-log-streamer.outputs.CloudWatchLogsRoleARN
}