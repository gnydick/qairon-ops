variable "domain_name" {}

variable "fqdn_sub_domain" {}

variable "lb_subnet_ids" {
  type = set(string)
}
variable "route53_resource_zone_id" {}
variable "route53_public_zone_id" {}
variable "vpc_id" {}


variable "ingress_sg_ids" { type = set(string) }
variable "egress_sg_ids" { type = set(string) }

variable "ingress_cidrs" { type = set(string) }
variable "egress_cidrs" { type = set(string) }
variable "target_instance_id" {}
variable "alb_sg_id" {}
variable "target_port" {}
variable "exposed_port" {}
variable "internal" {
  type = bool
}
variable "listener_protocol" {}
variable "target_protocol" {}
