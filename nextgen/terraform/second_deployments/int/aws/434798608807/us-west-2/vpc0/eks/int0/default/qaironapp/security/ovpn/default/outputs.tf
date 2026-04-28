output "global_accelerator_arn" {
  value = module.global_accelerator.global_accelerator_arn
}

output "global_accelerator_dns" {
  value = module.global_accelerator.global_accelerator_dns
}

output "ga_listener_arn" {
  value = module.global_accelerator.ga_listener_arn
}

output "ga_endpoint_group_arn" {
  value = module.global_accelerator.ga_endpoint_group_arn
}