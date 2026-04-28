resource "aws_vpc_endpoint" "vpc-endpoint" {
  service_name = var.service_name
  vpc_id = var.vpc_id
  vpc_endpoint_type = "Interface"
  security_group_ids = [aws_security_group.vpc-endpoint.id]
  private_dns_enabled = true
  subnet_ids = var.subnet_ids
}

resource "aws_security_group" "vpc-endpoint" {
  name_prefix = "${var.name}-endpoint-access-sg"
  vpc_id = var.vpc_id
}
