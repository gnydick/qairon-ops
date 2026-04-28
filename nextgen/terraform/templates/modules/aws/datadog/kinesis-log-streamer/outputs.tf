output "stack-template-rendered" {
  value = data.template_file.kinesis_log_streamer_json.rendered
}