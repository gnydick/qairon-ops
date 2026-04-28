#################################################
### Global Accelerator (GA) outputs
#################################################
output "global_accelerator_arn" {
  value = aws_globalaccelerator_accelerator.global_accelerator.id
}

output "global_accelerator_dns" {
  value = aws_globalaccelerator_accelerator.global_accelerator.dns_name
}

output "global_accelerator_ips" {
  value = aws_globalaccelerator_accelerator.global_accelerator.ip_sets
}

#################################################
### GA Listener's outputs
#################################################

output "ga_listener_arn" {
  value = aws_globalaccelerator_listener.ga_listener.id
}

#################################################
### GA Endpoint Group (GA_EG) outputs
#################################################

output "ga_endpoint_group_arn" {
#  value = aws_globalaccelerator_endpoint_group.ga_endpoint_group[*].arn
  value = tomap({
  for v, ga_endpoint_group in aws_globalaccelerator_endpoint_group.ga_endpoint_group : v => ga_endpoint_group.id
  })
}