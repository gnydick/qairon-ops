locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}


module "jenkins-endpoint" {
  source       = "../../../../../../templates/modules/aws/vpc_endpoint_spoke"
  service_name = var.service_name
  vpc_id       = local.vpc_id
  subnet_ids   = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["vpce"]
  name         = "jenkins"
}

locals {
  private_cidrs = tolist([
  for type, subnets in data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"] : subnets
  ])
}


resource "aws_security_group_rule" "jenkins-in-ssl" {
  cidr_blocks       = flatten(local.private_cidrs)
  from_port         = 443
  protocol          = "tcp"
  security_group_id = module.jenkins-endpoint.vpc-endpoint-sg-id
  to_port           = 443
  type              = "ingress"
}
