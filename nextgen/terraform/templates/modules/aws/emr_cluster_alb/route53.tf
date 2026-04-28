module "lb_dns_alias" {
  depends_on = [aws_lb.apps-lb]
  source = "../route53_alias"
  name             = format("%s-ui", var.cluster_name)
  record           = aws_lb.apps-lb.dns_name
  instance_zone_id = aws_lb.apps-lb.zone_id
  record_zone_id   = var.route53_zone_id
}
