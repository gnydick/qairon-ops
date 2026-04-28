#################################################
### Global Accelerator (GA)
#################################################

resource "aws_globalaccelerator_accelerator" "global_accelerator" {
  name            = var.ga_name
  ip_address_type = var.ip_address_type
  enabled         = true

  attributes {
    flow_logs_enabled   = var.flow_logs_enabled
    flow_logs_s3_bucket = var.flow_logs_s3_bucket
  }
}

#################################################
### GA Listener
#################################################

resource "aws_globalaccelerator_listener" "ga_listener" {
  accelerator_arn = aws_globalaccelerator_accelerator.global_accelerator.id
  client_affinity = var.ga_list_client_affinity
  protocol        = var.ga_list_protocol

  dynamic "port_range" {
    for_each = var.ga_listener_ports
    content {
      from_port = port_range.key
      to_port   = port_range.value
    }
  }
}

#################################################
### GA Endpoint Group (GA_EG)
#################################################

resource "aws_globalaccelerator_endpoint_group" "ga_endpoint_group" {
  for_each = toset(var.ga_eg_lb_endpoint_id)
  listener_arn = aws_globalaccelerator_listener.ga_listener.id
  endpoint_group_region = var.ga_eg_region
  endpoint_configuration {
    endpoint_id = each.key
    weight      = var.ga_eg_weight
    client_ip_preservation_enabled = var.client_ip_preservation_enabled
  }
}