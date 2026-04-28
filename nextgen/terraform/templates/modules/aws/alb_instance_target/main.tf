resource "aws_lb_target_group" "app-tg" {
  health_check {
    protocol = var.target_protocol
    path = var.health_check_path
    matcher = var.health_check_matcher
  }
  protocol = var.target_protocol
  vpc_id = var.vpc_id
  target_type = "instance"
  port = var.target_port
  tags = {
    Name: var.targetgroup_name
  }
  lifecycle {
    create_before_destroy = false
  }
}

resource "aws_lb_target_group_attachment" "target-group-attachment" {
  depends_on = [aws_lb_target_group.app-tg]
  target_group_arn = aws_lb_target_group.app-tg.arn
  target_id        = var.instance_id
  port = var.target_port
  lifecycle {
    create_before_destroy = false
  }
}

resource "aws_lb_listener_certificate" "apps-listener-cert" {
  depends_on = [aws_lb_listener.apps-alb-listener]
  certificate_arn = var.cert_arn
  listener_arn    = aws_lb_listener.apps-alb-listener.arn
}


resource "aws_lb_listener" "apps-alb-listener" {
  depends_on = [aws_lb_target_group.app-tg]
  load_balancer_arn = var.alb_arn
  lifecycle {
    create_before_destroy = false
  }
  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.app-tg.arn
  }
  port = var.exposed_port
  protocol = var.listener_protocol
  certificate_arn = var.cert_arn
  tags = {
    Name:  var.listener_name
  }
}



