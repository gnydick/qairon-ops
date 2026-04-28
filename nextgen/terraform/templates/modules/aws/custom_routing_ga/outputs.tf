#################################################
### Custom Routing Global Accelerator (GA) outputs
#################################################
output "global_accelerator_id" {
  value = aws_globalaccelerator_custom_routing_accelerator.custom_routing_ga.id
}


output "global_accelerator_ip_address_type" {
  value = aws_globalaccelerator_custom_routing_accelerator.custom_routing_ga.ip_address_type
}


output "game_server_group_endpoint_group_id" {
  value = aws_globalaccelerator_custom_routing_endpoint_group.custom_routing_endpoint_group.id
}

output "global_accelerator_dns_name" {
  value = aws_globalaccelerator_custom_routing_accelerator.custom_routing_ga.dns_name
}

output "global_accelerator_hosted_zone_id" {
  value = aws_globalaccelerator_custom_routing_accelerator.custom_routing_ga.hosted_zone_id
}

output "global_accelerator_ip_sets" {
  value = aws_globalaccelerator_custom_routing_accelerator.custom_routing_ga.ip_sets
}