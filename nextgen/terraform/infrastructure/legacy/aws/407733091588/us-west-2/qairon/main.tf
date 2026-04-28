resource "aws_route53_zone_association" "qairon-infra" {
  for_each = var.vpc_ids
  vpc_id =  each.value
  zone_id = var.zone_id
}

module "qairon-endpoint" {
  for_each = var.vpc_ids
  source = "../../../../../../templates/modules/aws/vpc_endpoint_spoke"
  service_name = "com.amazonaws.vpce.us-west-2.vpce-svc-04bfafad453897296"
  vpc_id = each.value
}

resource "aws_security_group_rule" "qairon-in" {
  for_each = var.vpc_ids
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 5001
  protocol = "tcp"
  security_group_id = module.qairon-endpoint[each.key].vpc-endpoint-sg-id
  to_port = 5001
  type = "ingress"
}
resource "aws_security_group_rule" "out-to-qairon" {
  for_each = var.vpc_ids
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 5001
  protocol = "tcp"
  security_group_id = module.qairon-endpoint[each.key].vpc-endpoint-sg-id
  to_port = 5001
  type = "egress"
}
