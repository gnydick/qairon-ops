output "templ" {
  value = module.datadog_forwarder.templ
}


output "stack-template-rendered" {
  value = module.datadog_forwarder.stack-template-rendered
}

output "datadog_delivery_stream_arn" {
  value = module.datadog_forwarder.datadog_delivery_stream_arn
}