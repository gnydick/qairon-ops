

output "templ" {
  value = module.gamelift.templ
}


output "stack-template-rendered" {
  value = module.gamelift.stack-template-rendered
}

output "dd-api-key-arn" {
  value = data.terraform_remote_state.federationspoke.outputs.dd-api-key-arn
}

output "datadog_delivery_stream_arn" {
  value = module.gamelift.datadog_delivery_stream_arn
}