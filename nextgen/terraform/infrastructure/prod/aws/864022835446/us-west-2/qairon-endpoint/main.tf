locals {
  vpc_id             = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  private_subnets = toset(flatten([
    for net_name, subnets in data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"] : subnets]))

}


module "qairon-endpoint" {
  source = "../../../../../../templates/modules/aws/vpc_endpoint_spoke"
  service_name = var.service_name
  vpc_id = local.vpc_id
  subnet_ids   = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["vpce"]
  name = "qairon"
}

resource "aws_security_group_rule" "qairon-in" {
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 5001
  protocol = "tcp"
  security_group_id = module.qairon-endpoint.vpc-endpoint-sg-id
  to_port = 5001
  type = "ingress"
}
resource "aws_security_group_rule" "qairon-in-ssl" {
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 443
  protocol = "tcp"
  security_group_id = module.qairon-endpoint.vpc-endpoint-sg-id
  to_port = 443
  type = "ingress"
}

resource "aws_security_group_rule" "out-to-qairon" {
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 5001
  protocol = "tcp"
  security_group_id = module.qairon-endpoint.vpc-endpoint-sg-id
  to_port = 5001
  type = "egress"
}

resource "aws_security_group_rule" "out-to-qairon-ssl" {
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 443
  protocol = "tcp"
  security_group_id = module.qairon-endpoint.vpc-endpoint-sg-id
  to_port = 443
  type = "egress"
}
