module "presto-prod-trel-alb" {
  source        = "../../../../../../../../templates/modules/aws/alb_with_cidrs_and_sgs"
  lb_subnet_ids = toset(["subnet-05c93a63b23f0cdac", "subnet-0153981400293cf1b"]) #toset([data.aws_subnet.emr_subnet_a.id, data.aws_subnet.emr_subnet_b.id])

  route53_public_zone_id   = data.aws_route53_zone.public_zone.zone_id
  route53_resource_zone_id = data.aws_route53_zone.public_zone.id
  vpc_id                   = local.vpc_id
  alb_sg_id                = aws_security_group.alb_sg.id

  egress_cidrs  = []
  egress_sg_ids = toset([data.aws_security_group.sg_named_default.id])

  domain_name     = "presto-prod-trel"
  fqdn_sub_domain = var.fqdn_sub_domain

  ingress_cidrs  = local.whitelist
  ingress_sg_ids = toset([data.aws_security_group.sg_named_default.id])

  target_instance_id = data.aws_instance.master.id
  exposed_port       = 443
  target_port        = 8446
  listener_protocol    = "HTTPS"
  internal           = false
  target_protocol = "HTTPS"
}


resource "aws_security_group" "alb_sg" {
  name_prefix = "trel-poc"
  vpc_id      = local.vpc_id
}

resource "aws_security_group_rule" "whitelist-to-lb" {
  description       = "inbound access to trel-poc lb"
  from_port         = 443
  protocol          = "tcp"
  security_group_id = aws_security_group.alb_sg.id
  type              = "ingress"
  cidr_blocks       = local.whitelist
  to_port           = 443
}

# hack to add whitelist to presto-sg
resource "aws_security_group_rule" "lb-to-presto-rule" {
  from_port         = 8446
  protocol          = "tcp"
  security_group_id = data.aws_security_group.sg_named_default.id
  to_port           = 8446
  type              = "ingress"
  cidr_blocks       = local.whitelist
}

