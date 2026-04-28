data "aws_lb" "ovpn-nlb" {
  tags = {
    Name = "qairon-security-ovpn-default"
  }
}

data "aws_route53_zone" "public-infra-qairon-zone" {
  name = "infra.qairon.com"
  private_zone = false
}
