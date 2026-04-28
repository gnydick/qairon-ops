#################################################
### Custom Routing Global Accelerator (GA)
#################################################


resource "aws_globalaccelerator_custom_routing_accelerator" "custom_routing_ga" {
  name            = var.name
  ip_address_type = var.ip_address_type
  enabled         = true

  attributes {
    flow_logs_s3_prefix = "flow/"
    flow_logs_enabled   = var.flow_logs_enabled
    flow_logs_s3_bucket = var.flow_logs_s3_bucket
  }
}


resource "aws_globalaccelerator_custom_routing_listener" "custom_routing_listener" {
  accelerator_arn =  aws_globalaccelerator_custom_routing_accelerator.custom_routing_ga.id

  port_range {
    from_port = var.from_port
    to_port = var.to_port
  }

}


resource "aws_globalaccelerator_custom_routing_endpoint_group" "custom_routing_endpoint_group" {
  listener_arn = aws_globalaccelerator_custom_routing_listener.custom_routing_listener.id
  destination_configuration {
    from_port = var.endpoint_group_from_port
    to_port = var.endpoint_group_to_port
    protocols = ["UDP", "TCP"]
  }
  lifecycle {
    ignore_changes = [endpoint_configuration]
  }

}

