module "ga_logs_s3_bucket" {
  source        = "../../../../../../../templates/modules/aws/s3_uniq_v2"
  bucket_prefix = var.name
  tags          = {
    "OrgId" = var.org_id,
    "org_id" = var.org_id
  }
}


module "ga_configuration" {
  source                   = "../../../../../../../templates/modules/aws/custom_routing_ga"
  flow_logs_enabled        = true
  flow_logs_s3_bucket      = module.ga_logs_s3_bucket.bucket_name
  name                     = var.name
  ip_address_type          = var.cust_route_ga_config["ip_address_type"]
  from_port                = var.cust_route_ga_config["from_port"]
  to_port                  = var.cust_route_ga_config["to_port"]
  endpoint_group_from_port = var.cust_route_ga_config["endpoint_group_from_port"]
  endpoint_group_to_port   = var.cust_route_ga_config["endpoint_group_to_port"]
}

variable "public_zone_id" {}
resource "aws_route53_record" "public" {
  name    = "ga"
  type    = "A"
  zone_id = var.public_zone_id
  alias {
    evaluate_target_health = false
    name                   = module.ga_configuration.global_accelerator_dns_name
    zone_id                = module.ga_configuration.global_accelerator_hosted_zone_id
  }
}

variable "private_zone_id" {}
resource "aws_route53_record" "private" {
  name    = "ga"
  type    = "A"
  zone_id = var.private_zone_id
  alias {
    evaluate_target_health = false
    name                   = module.ga_configuration.global_accelerator_dns_name
    zone_id                = module.ga_configuration.global_accelerator_hosted_zone_id
  }
}