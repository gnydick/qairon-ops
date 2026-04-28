data "aws_route53_zone" "email-zone" {
  name = var.full_domain
  private_zone = false
}