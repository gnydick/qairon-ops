## ingress ###############
resource "aws_security_group_rule" "sgs_ingress" {
  description              = "inbound access to trel-poc lb"
  for_each                 = var.ingress_sg_ids
  from_port                = 0
  protocol                 = -1
  security_group_id        = var.alb_sg_id
  to_port                  = 0
  type                     = "ingress"
  source_security_group_id = each.key
}

##########################


## egress ###############

resource "aws_security_group_rule" "cidrs_egress" {
  description       = "from lb to cidrs"
  count             = length(var.egress_cidrs) > 0 ? 1 : 0
  from_port         = 0
  protocol          = -1
  security_group_id = var.alb_sg_id
  to_port           = 0
  type              = "egress"
  cidr_blocks       = var.egress_cidrs
}



resource "aws_security_group_rule" "lb-to-sgs-egress" {
  description              = "from lb to sgs"
  for_each                 = var.egress_sg_ids
  from_port                = 0
  protocol                 = -1
  security_group_id        = var.alb_sg_id
  to_port                  = 0
  type                     = "egress"
  source_security_group_id = each.key
}

#########################

resource "aws_lb" "lb" {
  depends_on                       = [aws_acm_certificate.cert]
  load_balancer_type               = "application"
  internal                         = var.internal
  subnets                          = var.lb_subnet_ids
  enable_cross_zone_load_balancing = true
  security_groups                  = [var.alb_sg_id]
  lifecycle {
    create_before_destroy = true
  }
  tags = {
    Name : format("%s", var.domain_name)
    VpcId : var.vpc_id
  }
}


resource "aws_acm_certificate" "cert" {
  domain_name       = format("%s.%s", var.domain_name, var.fqdn_sub_domain)
  validation_method = "DNS"
  lifecycle {
    create_before_destroy = true
  }
  tags = {
    Name : format("%s", var.domain_name)
    VpcId : var.vpc_id
  }
}


resource "aws_route53_record" "cert-validation" {
  for_each = {
    for dvo in aws_acm_certificate.cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = var.route53_public_zone_id
}

