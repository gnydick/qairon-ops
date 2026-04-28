module "ganglia" {
  source               = "../alb_instance_target"
  alb_arn              = aws_lb.apps-lb.arn
  app                  = "ganglia"
  cert_arn             = aws_acm_certificate.apps-cert.arn
  listener_name        = var.cluster_name
  exposed_port         = 443
  instance_id          = data.aws_instance.master.id
  target_port          = 80
  vpc_id               = var.vpc_id
  health_check_matcher = "200-399"
  health_check_path    = "/ganglia"
  targetgroup_name       = format("%s-ganglia", var.cluster_name)
  listener_protocol = "HTTPS"
  target_protocol = var.target_protocol
}

module "yarn_resource_manager" {
  source               = "../alb_instance_target"
  alb_arn              = aws_lb.apps-lb.arn
  app                  = "yarn_resource_manager"
  cert_arn             = aws_acm_certificate.apps-cert.arn
  listener_name        = var.cluster_name
  exposed_port         = 8088
  instance_id          = data.aws_instance.master.id
  target_port          = 8088
  vpc_id               = var.vpc_id
  health_check_matcher = "200-399"
  health_check_path    = "/"
  targetgroup_name       = format("%s-yarn_resource_manager", var.cluster_name)
  listener_protocol = "HTTPS"
  target_protocol = var.target_protocol
}

module "livy" {
  source               = "../alb_instance_target"
  alb_arn              = aws_lb.apps-lb.arn
  app                  = "livy"
  cert_arn             = aws_acm_certificate.apps-cert.arn
  listener_name        = var.cluster_name
  exposed_port         = 8998
  instance_id          = data.aws_instance.master.id
  target_port          = 8998
  vpc_id               = var.vpc_id
  health_check_matcher = "200-399"
  health_check_path    = "/"
  targetgroup_name       = format("%s-livy", var.cluster_name)
  listener_protocol = "HTTPS"
  target_protocol = var.target_protocol
}


module "jupyter" {
  source               = "../alb_instance_target"
  alb_arn              = aws_lb.apps-lb.arn
  app                  = "jupyter"
  cert_arn             = aws_acm_certificate.apps-cert.arn
  listener_name        = var.cluster_name
  exposed_port         = 9443
  instance_id          = data.aws_instance.master.id
  target_port          = 9443
  vpc_id               = var.vpc_id
  health_check_matcher = "200-399"
  health_check_path    = "/"
  targetgroup_name       = format("%s-jupyter", var.cluster_name)
  listener_protocol = "HTTPS"
  target_protocol = var.target_protocol
}

module "tez" {
  source               = "../alb_instance_target"
  alb_arn              = aws_lb.apps-lb.arn
  app                  = "tez"
  cert_arn             = aws_acm_certificate.apps-cert.arn
  listener_name        = var.cluster_name
  exposed_port         = 8080
  instance_id          = data.aws_instance.master.id
  target_port          = 8080
  vpc_id               = var.vpc_id
  health_check_matcher = "200-399"
  health_check_path    = "/tez-ui"
  targetgroup_name       = format("%s-tez", var.cluster_name)
  listener_protocol = "HTTPS"
  target_protocol = var.target_protocol
}

module "spark" {
  source               = "../alb_instance_target"
  alb_arn              = aws_lb.apps-lb.arn
  app                  = "spark"
  cert_arn             = aws_acm_certificate.apps-cert.arn
  listener_name        = var.cluster_name
  exposed_port         = 18080
  instance_id          = data.aws_instance.master.id
  target_port          = 18080
  vpc_id               = var.vpc_id
  health_check_matcher = "200-399"
  health_check_path    = "/"
  targetgroup_name       = format("%s-spark", var.cluster_name)
  listener_protocol = "HTTPS"
  target_protocol = var.target_protocol
}


module "hue" {
  source               = "../alb_instance_target"
  alb_arn              = aws_lb.apps-lb.arn
  app                  = "hue"
  cert_arn             = aws_acm_certificate.apps-cert.arn
  listener_name        = var.cluster_name
  exposed_port         = 8888
  instance_id          = data.aws_instance.master.id
  target_port          = 8888
  vpc_id               = var.vpc_id
  health_check_matcher = "200-399"
  health_check_path    = "/"
  targetgroup_name       = format("%s-hue", var.cluster_name)
  listener_protocol = "HTTPS"
  target_protocol = var.target_protocol
}
