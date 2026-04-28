locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

resource "aws_route53_zone_association" "qairon-infra" {
  vpc_id  = local.vpc_id
  zone_id = var.zone_id
}

module "qairon-endpoint" {
  source       = "../../../../../../templates/modules/aws/vpc_endpoint_spoke"
  service_name = "com.amazonaws.vpce.us-west-2.vpce-svc-060810a91f8662741"
  vpc_id       = local.vpc_id
  subnet_ids   = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["vpce"]
  name         = "qairon"
}
locals {
  private_cidrs = tolist([
  for type, subnets in data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"] : subnets
  ])
}

resource "aws_security_group_rule" "qairon-in" {
  cidr_blocks       = flatten(local.private_cidrs)
  from_port         = 443
  protocol          = "tcp"
  security_group_id = module.qairon-endpoint.vpc-endpoint-sg-id
  to_port           = 443
  type              = "ingress"
}