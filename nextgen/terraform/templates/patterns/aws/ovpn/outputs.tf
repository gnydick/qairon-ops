output "ovpn-nlb-sg" {
  value = aws_security_group.ovpn-sg.id
}
output "secrets" {
  value = module.secrets.secrets
}

output "sa_role_arn" {
  value = module.service_account.role_arn
}

output "sa_role_name" {
  value = module.service_account.role_name
}

