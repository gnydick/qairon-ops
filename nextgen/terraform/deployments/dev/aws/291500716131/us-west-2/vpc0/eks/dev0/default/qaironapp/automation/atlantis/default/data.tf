data "aws_route53_zone" "public-zone" {
  name = "dev.di.imvu.gen2.ops.tl"
  private_zone = true
}
