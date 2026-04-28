locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

### this NLB will have ALB(jenkins helm chart ingress) as source
resource "aws_lb" "jenkins-nlb" {
  name               = "jenkins-nlb"
  internal           = true
  load_balancer_type = "network"
  subnets            = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["nlb"]
}

resource "aws_lb_target_group" "jenkins-nlb-tg" {
  port        = 443
  protocol    = "TCP"
  vpc_id      = local.vpc_id
  target_type = "alb"

  health_check {
    path                = "/health"
    port                = 80
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    interval            = 30
  }
}

resource "aws_lb_target_group_attachment" "alb_attachment" {
  target_group_arn = aws_lb_target_group.jenkins-nlb-tg.arn
  target_id        = data.aws_resourcegroupstaggingapi_resources.jenkins-alb.resource_tag_mapping_list[0].resource_arn
}

resource "aws_lb_listener" "jenkins-nlb-listener" {
  load_balancer_arn = aws_lb.jenkins-nlb.arn
  port              = "443"
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.jenkins-nlb-tg.arn
  }
}

resource "aws_route53_record" "jenkins-nlb" {
  zone_id = data.terraform_remote_state.route53.outputs.private_hosted_zone_id
  name    = "jenkins.infra.qairon.com"
  type    = "A"

  alias {
    name                   = aws_lb.jenkins-nlb.dns_name
    zone_id                = aws_lb.jenkins-nlb.zone_id
    evaluate_target_health = true
  }
}