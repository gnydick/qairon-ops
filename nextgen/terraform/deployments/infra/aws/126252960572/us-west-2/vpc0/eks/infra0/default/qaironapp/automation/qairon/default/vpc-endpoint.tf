resource "aws_vpc_endpoint_service" "qairon-service" {
  acceptance_required = false
  network_load_balancer_arns = [
    data.aws_lb.qairon-nlb.arn]
  allowed_principals = var.endpoint_service_principals
  private_dns_name = "qairon.infra.qairon.com"
  tags = {
    "Name": "qairon"
  }

}

resource "aws_route53_record" "qairon-domain-validation" {
  depends_on = [
    aws_vpc_endpoint_service.qairon-service]
  records = [
    aws_vpc_endpoint_service.qairon-service.private_dns_name_configuration[0].value]
  name = aws_vpc_endpoint_service.qairon-service.private_dns_name_configuration[0].name
  type = aws_vpc_endpoint_service.qairon-service.private_dns_name_configuration[0].type
  zone_id = data.aws_route53_zone.public-infra-qairon-zone.zone_id
  ttl = 1800
}


resource "aws_security_group" "qairon-access-sg" {
  name = "qairon-access-sg"
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

resource "aws_security_group_rule" "qairon-in" {
  cidr_blocks = [
    "0.0.0.0/0"]
  from_port = 5001
  protocol = "tcp"
  security_group_id = aws_security_group.qairon-access-sg.id
  to_port = 5001
  type = "ingress"
}

resource "aws_security_group_rule" "qairon-in-ssl" {
  cidr_blocks = [
    "0.0.0.0/0"]
  from_port = 443
  protocol = "tcp"
  security_group_id = aws_security_group.qairon-access-sg.id
  to_port = 443
  type = "ingress"
}
