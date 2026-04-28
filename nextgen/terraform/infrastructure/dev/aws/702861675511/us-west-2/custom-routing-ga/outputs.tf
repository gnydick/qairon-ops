output "global_accelerator_id" {
  value = module.ga_configuration.global_accelerator_id
}
output "global_accelerator_ip_address_type" {
  value = module.ga_configuration.global_accelerator_ip_address_type
}

output "global_accelerator_name" {
  value = var.name
}

output "game_server_group_endpoint_group_id" {
  value = module.ga_configuration.game_server_group_endpoint_group_id
}

output "flow_log_bucket" {
  value = module.ga_logs_s3_bucket.bucket_name
}