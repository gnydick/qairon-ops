# resource "aws_acm_certificate" "p4proxy" {
#   domain_name = "p4proxy.infra.qairon.com"
#   validation_method = "DNS"
#
#   lifecycle {
#     create_before_destroy = true
#   }
#
# }
#
# resource "aws_route53_record" "p4proxy" {
#   for_each = {
#     for dvo in aws_acm_certificate.p4proxy.domain_validation_options : dvo.domain_name => {
#       name   = dvo.resource_record_name
#       record = dvo.resource_record_value
#       type   = dvo.resource_record_type
#     }
#   }
#
#   allow_overwrite = true
#   name            = each.value.name
#   records         = [each.value.record]
#   ttl             = 60
#   type            = each.value.type
#   zone_id         = data.terraform_remote_state.route53.outputs.public_hosted_zone_id
# }
