locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}


module "jenkins-endpoint" {
  source = "../../../../../../templates/modules/aws/vpc_endpoint_spoke"
  service_name = var.service_name
  vpc_id = local.vpc_id
  subnet_ids = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["eks_nodes"]
  name = "jenkins"
}

resource "aws_security_group_rule" "jenkins-in" {
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 8080
  protocol = "tcp"
  security_group_id = module.jenkins-endpoint.vpc-endpoint-sg-id
  to_port = 8080
  type = "ingress"
}
resource "aws_security_group_rule" "out-to-jenkins" {
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 8080
  protocol = "tcp"
  security_group_id = module.jenkins-endpoint.vpc-endpoint-sg-id
  to_port = 8080
  type = "egress"
}

resource "aws_security_group_rule" "jenkins-in-ssl" {
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 443
  protocol = "tcp"
  security_group_id = module.jenkins-endpoint.vpc-endpoint-sg-id
  to_port = 443
  type = "ingress"
}
resource "aws_security_group_rule" "out-to-jenkins-ssl" {
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 443
  protocol = "tcp"
  security_group_id = module.jenkins-endpoint.vpc-endpoint-sg-id
  to_port = 443
  type = "egress"
}