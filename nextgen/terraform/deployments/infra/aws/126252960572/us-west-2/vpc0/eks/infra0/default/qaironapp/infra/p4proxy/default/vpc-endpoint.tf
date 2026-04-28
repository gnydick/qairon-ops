# resource "aws_vpc_endpoint_service" "p4proxy-service" {
#   acceptance_required = false
#   network_load_balancer_arns = [
#     data.aws_lb.p4proxy-nlb.arn]
#   allowed_principals = var.endpoint_service_principals
#   private_dns_name = "p4proxy.infra.qairon.com"
#   tags = {
#     "Name": "p4proxy"
#   }
#
# }
#
# resource "aws_route53_record" "p4proxy-domain-validation" {
#   depends_on = [
#     aws_vpc_endpoint_service.p4proxy-service]
#   records = [
#     aws_vpc_endpoint_service.p4proxy-service.private_dns_name_configuration[0].value]
#   name = aws_vpc_endpoint_service.p4proxy-service.private_dns_name_configuration[0].name
#   type = aws_vpc_endpoint_service.p4proxy-service.private_dns_name_configuration[0].type
#   zone_id = data.aws_route53_zone.public-infra-qairon-zone.zone_id
#   ttl = 1800
# }