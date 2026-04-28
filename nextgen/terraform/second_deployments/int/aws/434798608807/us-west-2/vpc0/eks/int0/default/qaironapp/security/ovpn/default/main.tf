locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

data "aws_resourcegroupstaggingapi_resources" "ovpn-nlb" {
  resource_type_filters = [
    "elasticloadbalancing:loadbalancer"]

  tag_filter {
    key = "Name"
    values = [
      "int0-int-de-imvu-ovpn-default"]
  }
}

data "aws_lb" "ovpn-nlb" {
  arn = data.aws_resourcegroupstaggingapi_resources.ovpn-nlb.resource_tag_mapping_list[0].resource_arn
}



module "global_accelerator" {
  source = "../../../../../../../../../../../../../templates/modules/aws/global_accelerator"
  client_ip_preservation_enabled = false
  flow_logs_enabled = false
  flow_logs_s3_bucket = ""
  ga_eg_lb_endpoint_id = tolist([data.aws_lb.ovpn-nlb.id])
  ga_eg_weight = "128"
  ga_list_client_affinity = "SOURCE_IP"
  ga_list_protocol = "TCP"
  ga_listener_ports = var.ga_listener_ports_from_to
  ga_name = "dev-vpn-accel"
  ip_address_type = "IPV4"
  ga_eg_region = var.region
}

resource "aws_route53_record" "vpn-accel-dns-alias" {
  name    = var.vpn_name
  type    = "A"
  zone_id = data.terraform_remote_state.route53.outputs.public_hosted_zone_ids["int.de.imvu.gen2.ops.tl."]
  alias {
    evaluate_target_health = false
    name                   = module.global_accelerator.global_accelerator_dns
    zone_id                = "Z2BJ6XQ5FK7U4H"
  }
}
