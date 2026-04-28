module "target" {
  source               = "../alb_instance_target"
  alb_arn              = aws_lb.lb.arn
  app                  = var.domain_name
  cert_arn             = aws_acm_certificate.cert.arn
  listener_name        = var.domain_name
  exposed_port         = var.exposed_port
  instance_id          = var.target_instance_id
  target_port          = var.target_port
  vpc_id               = var.vpc_id
  health_check_matcher = "200-399"
  health_check_path    = ""
  targetgroup_name     = var.domain_name
  listener_protocol    = var.listener_protocol
  target_protocol      = var.target_protocol
}

