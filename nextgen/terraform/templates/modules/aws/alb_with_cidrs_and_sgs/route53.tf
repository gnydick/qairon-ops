module "lb_dns_alias" {
  source = "../route53_alias"
  name             = format("%s", var.domain_name)
  record           = aws_lb.lb.dns_name
  instance_zone_id = aws_lb.lb.zone_id
  record_zone_id   = var.route53_resource_zone_id
}
