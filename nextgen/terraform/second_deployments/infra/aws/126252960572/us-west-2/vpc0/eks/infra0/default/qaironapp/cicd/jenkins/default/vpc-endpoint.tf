resource "aws_vpc_endpoint_service" "jenkins-service" {
  acceptance_required = false
  network_load_balancer_arns = [
    aws_lb.jenkins-nlb.arn]
  allowed_principals = var.endpoint_service_principals
  private_dns_name = "jenkins.infra.qairon.com"
  tags = {
    "Name": "jenkins"
  }
}

resource "aws_route53_record" "jenkins-domain-validation" {
  depends_on = [
    aws_vpc_endpoint_service.jenkins-service]
  records = [
    aws_vpc_endpoint_service.jenkins-service.private_dns_name_configuration[0].value]
  name = aws_vpc_endpoint_service.jenkins-service.private_dns_name_configuration[0].name
  type = aws_vpc_endpoint_service.jenkins-service.private_dns_name_configuration[0].type
  zone_id = data.terraform_remote_state.route53.outputs.public_hosted_zone_id
  ttl = 1800
}


resource "aws_security_group" "jenkins-access-sg" {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  name = "jenkins-access-sg"
}

resource "aws_security_group_rule" "jenkins-in" {
  cidr_blocks = [
    "0.0.0.0/0"]
  from_port = 8080
  protocol = "tcp"
  security_group_id = aws_security_group.jenkins-access-sg.id
  to_port = 8080
  type = "ingress"
}

resource "aws_security_group_rule" "jenkins-in-ssl" {
  cidr_blocks = [
    "0.0.0.0/0"]
  from_port = 443
  protocol = "tcp"
  security_group_id = aws_security_group.jenkins-access-sg.id
  to_port = 443
  type = "ingress"
}

