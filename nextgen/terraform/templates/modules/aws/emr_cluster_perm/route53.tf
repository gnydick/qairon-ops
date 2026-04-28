resource "aws_route53_record" "default" {
  depends_on = [aws_emr_cluster.default]
  name    = var.cluster_name
  zone_id = var.private_zone_id
  type    = "CNAME"
  ttl     = 60
  records = [aws_emr_cluster.default.master_public_dns]
  lifecycle {
    create_before_destroy = false
  }
}
