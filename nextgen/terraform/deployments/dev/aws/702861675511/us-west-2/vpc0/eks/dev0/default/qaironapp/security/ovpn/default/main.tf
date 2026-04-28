locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

resource "aws_security_group" "ovpn-sg" {
  name_prefix = "ovpn-sg-"
  vpc_id = local.vpc_id
}

resource "aws_security_group_rule" "internet-to-vpn" {
  cidr_blocks = [ "0.0.0.0/0" ]
  protocol = "tcp"
  security_group_id = aws_security_group.ovpn-sg.id
  from_port = 31304
  to_port = 31304
  type = "ingress"

}

resource "aws_security_group_rule" "internet-to-instances" {
  protocol = "tcp"
  security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["dev0"]
  from_port = 31304
  to_port = 31304
  type = "ingress"
  cidr_blocks = [ "0.0.0.0/0" ]
}

module "service_account" {
  source = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["dev0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["dev0"]
  role_name = "ovpn-default"
  sa = "system:serviceaccount:qairon-security:ovpn-default"
}

data "aws_resourcegroupstaggingapi_resources" "ovpn-nlb" {
  resource_type_filters = [
    "elasticloadbalancing:loadbalancer"]

  tag_filter {
    key = "Name"
    values = [
      "qairon-security-ovpn-default"]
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

  name    = "global-vpn"
  type    = "A"
  zone_id = "Z099556039N7XC01OMLTL"
  alias {
    evaluate_target_health = false
    name                   = "ad8ab7da1fdff57f8.awsglobalaccelerator.com"
    zone_id                = "Z2BJ6XQ5FK7U4H"
  }
}

