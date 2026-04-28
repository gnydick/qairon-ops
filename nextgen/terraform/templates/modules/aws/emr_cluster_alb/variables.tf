variable "additional_master_sg_ids" {}
variable "cert_domain" {}
variable "cluster_name" {}
variable "lb_subnet_accessor_cidrs" {  type = set(string)}
variable "lb_subnet_ids" {  type = set(string)}
variable "managed_master_service_group" {}
variable "managed_slave_service_group" {}
variable "master_public_dns" {}
variable "route53_public_zone_id" {}
variable "route53_zone_id" {}
variable "vpc_id" {}
variable "cluster_id" {}
variable "target_protocol" {}
