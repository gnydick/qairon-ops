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

