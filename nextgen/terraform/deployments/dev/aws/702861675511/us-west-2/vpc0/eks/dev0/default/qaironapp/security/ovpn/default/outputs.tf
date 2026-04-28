output "ovpn-nlb-sg" {
  value = aws_security_group.ovpn-sg.id
}
output "secrets" {
  value = module.secrets.secrets
}

output "role_arn" {
  value = module.service_account.role_arn
}

output "role_name" {
  value = module.service_account.role_name
}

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