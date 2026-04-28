resource "aws_vpc_endpoint_service" "p4proxy-service" {
  acceptance_required = false
  network_load_balancer_arns = [
    data.aws_lb.p4proxy-nlb.arn]
  allowed_principals = var.endpoint_service_principals
  private_dns_name = "p4proxy.infra.qairon.com"
  tags = {
    "Name": "p4proxy"
  }
}

resource "aws_route53_record" "p4proxy-domain-validation" {
  depends_on = [
    aws_vpc_endpoint_service.p4proxy-service]
  records = [
    aws_vpc_endpoint_service.p4proxy-service.private_dns_name_configuration[0].value]
  name = aws_vpc_endpoint_service.p4proxy-service.private_dns_name_configuration[0].name
  type = aws_vpc_endpoint_service.p4proxy-service.private_dns_name_configuration[0].type
  zone_id = data.terraform_remote_state.route53.outputs.public_hosted_zone_id
  ttl = 1800
}


resource "aws_security_group" "p4proxy-access-sg" {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  name = "p4proxy-access-sg"
}


resource "aws_security_group_rule" "p4proxy-in-ssl" {
  cidr_blocks = [
    "0.0.0.0/0"]
  from_port = 1666
  protocol = "tcp"
  security_group_id = aws_security_group.p4proxy-access-sg.id
  to_port = 1666
  type = "ingress"
}

