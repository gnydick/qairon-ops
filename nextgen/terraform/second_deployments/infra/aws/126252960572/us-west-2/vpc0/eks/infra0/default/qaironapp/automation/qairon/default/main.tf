#locals {
#  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
#}
#
#### this NLB will have ALB(qairon helm chart ingress) as source
#### Tag needed for vpc_endpoint_service (qairon terraform directory)
#resource "aws_lb" "qairon-nlb" {
#  name               = "qairon-nlb"
#  internal           = true
#  load_balancer_type = "network"
#  subnets            = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["nlb"]
#  tags               = { "Name" : "qairon-default-nlb" }
#}
#
#resource "aws_lb_target_group" "qairon-nlb-tg-https" {
#  port        = 443
#  protocol    = "TCP"
#  vpc_id      = local.vpc_id
#  target_type = "alb"
#
#  health_check {
#    path                = "/admin/"
#    port                = 5001
#    protocol            = "HTTP"
#    healthy_threshold   = 3
#    unhealthy_threshold = 3
#    interval            = 30
#  }
#}
#
#resource "aws_lb_target_group" "qairon-nlb-tg-http" {
#  port        = 5001
#  protocol    = "TCP"
#  vpc_id      = local.vpc_id
#  target_type = "alb"
#
#  health_check {
#    path                = "/admin/"
#    port                = 5001
#    protocol            = "HTTP"
#    healthy_threshold   = 3
#    unhealthy_threshold = 3
#    interval            = 30
#  }
#}
##
##resource "aws_lb_target_group_attachment" "alb_attachment-https" {
##  target_group_arn = aws_lb_target_group.qairon-nlb-tg-https.arn
##  target_id        = data.aws_resourcegroupstaggingapi_resources.qairon-nlb.resource_tag_mapping_list[0].resource_arn
##}
##
##resource "aws_lb_target_group_attachment" "alb_attachment-http" {
##  target_group_arn = aws_lb_target_group.qairon-nlb-tg-http.arn
##  target_id        = data.aws_resourcegroupstaggingapi_resources.qairon-nlb.resource_tag_mapping_list[0].resource_arn
##}
#
#resource "aws_lb_listener" "qairon-nlb-listener-https" {
#  load_balancer_arn = aws_lb.qairon-nlb.arn
#  port              = "443"
#  protocol          = "TCP"
#
#  default_action {
#    type             = "forward"
#    target_group_arn = aws_lb_target_group.qairon-nlb-tg-https.arn
#  }
#}
#
#resource "aws_lb_listener" "qairon-nlb-listener-http" {
#  load_balancer_arn = aws_lb.qairon-nlb.arn
#  port              = "5001"
#  protocol          = "TCP"
#
#  default_action {
#    type             = "forward"
#    target_group_arn = aws_lb_target_group.qairon-nlb-tg-http.arn
#  }
#}
#
#resource "aws_route53_record" "qairon-nlb" {
#  zone_id = "Z03078852HZQ9URSMWTU6"
#  name    = "qairon.infra.qairon.com"
#  type    = "A"
#
#  alias {
#    name                   = aws_lb.qairon-nlb.dns_name
#    zone_id                = aws_lb.qairon-nlb.zone_id
#    evaluate_target_health = true
#  }
#}