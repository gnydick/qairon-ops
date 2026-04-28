resource "aws_security_group" "lb_sg" {
  description = format("sg for lb for emr cluster %s", var.cluster_name)
  name = format("%s-lb-sg", var.cluster_name)
  tags = {
    Name : format("%s-lb-sg", var.cluster_name)
    VpcId : var.vpc_id
  }
  vpc_id = var.vpc_id
}

resource "aws_security_group_rule" "in-to-lb-ingress" {
  description = format("sgr for sg for lb for emr cluster %s", var.cluster_name)
  from_port         = 0
  protocol          = -1
  security_group_id = aws_security_group.lb_sg.id
  to_port           = 0
  type              = "ingress"
  cidr_blocks       = var.lb_subnet_accessor_cidrs
}


resource "aws_security_group_rule" "lb-to-additional_master_sg_ids-egress" {
  for_each                 = var.additional_master_sg_ids
  from_port                = 0
  protocol                 = -1
  security_group_id        = aws_security_group.lb_sg.id
  to_port                  = 0
  type                     = "egress"
  source_security_group_id = each.key
}



resource "aws_security_group_rule" "lb-to-managed_master_service_group-egress" {
  from_port                = 0
  protocol                 = -1
  security_group_id        = aws_security_group.lb_sg.id
  to_port                  = 0
  type                     = "egress"
  source_security_group_id = var.managed_master_service_group
}


resource "aws_security_group_rule" "lb-to-managed_slave_service_group-egress" {
  from_port                = 0
  protocol                 = -1
  security_group_id        = aws_security_group.lb_sg.id
  to_port                  = 0
  type                     = "egress"
  source_security_group_id = var.managed_slave_service_group
}


resource "aws_lb" "apps-lb" {
  depends_on         = [aws_acm_certificate.apps-cert]
  load_balancer_type = "application"
  internal           = true
  subnets            = var.lb_subnet_ids
  enable_cross_zone_load_balancing = true
  security_groups = [aws_security_group.lb_sg.id]
  lifecycle {
    create_before_destroy = true
  }
  tags = {
    Name : format("%s", var.cluster_name)
    VpcId : var.vpc_id
  }
}



resource "aws_acm_certificate" "apps-cert" {
  domain_name       = format("%s-ui.%s", var.cluster_name, var.cert_domain)
  validation_method = "DNS"
  lifecycle {
    create_before_destroy = true
  }
  tags = {
    Name : format("%s", var.cluster_name)
    VpcId : var.vpc_id
  }
}


resource "aws_route53_record" "apps-ui-cert-validation" {
  for_each = {
    for dvo in aws_acm_certificate.apps-cert.domain_validation_options : dvo.domain_name => {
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

