module "cluster" {
  source              = "../../../../../../../../templates/modules/aws/eks"
  vpc_id              = var.vpc_id
  private_subnets_ids = var.private_subnet_ids["eks_cp"]
  eks_config          = var.eks_config
  global_maps         = var.global_maps
  global_strings      = var.global_strings
}


resource "aws_security_group_rule" "windows_builders-jenkins-inbound" {
  security_group_id = module.cluster.nodes_security_group_id
  from_port = 8080
  protocol = "tcp"
  to_port = 8080
  type = "ingress"
  cidr_blocks = var.private_subnets["windows_asg"]
}

resource "aws_security_group_rule" "jenkins" {
  security_group_id = module.cluster.nodes_security_group_id
  from_port = 443
  protocol = "tcp"
  to_port = 443
  type = "ingress"
  cidr_blocks = data.terraform_remote_state.jenkins-endpoint.outputs.endpoint_subnet_cidr_blocks
}



resource "aws_security_group_rule" "rdp-out-to-builders" {
  security_group_id = module.cluster.nodes_security_group_id
  from_port = 3389
  protocol = "tcp"
  to_port = 3389
  type = "egress"
  cidr_blocks = var.private_subnets["windows_asg"]
}


resource "aws_security_group_rule" "winrm-in" {
  security_group_id = module.cluster.nodes_security_group_id
  from_port = 5985
  protocol = "tcp"
  to_port = 5986
  type = "egress"
  cidr_blocks = var.private_subnets["windows_asg"]
}

resource "aws_security_group_rule" "macos_builders-jenkins-inbound" {
  security_group_id = module.cluster.nodes_security_group_id
  from_port = 8080
  protocol = "tcp"
  to_port = 8080
  type = "ingress"
  cidr_blocks = var.private_subnets["macos_asg"]
}


resource "aws_security_group_rule" "eks-p4-outbound" {
  security_group_id = module.cluster.nodes_security_group_id
  from_port = 1666
  protocol = "tcp"
  to_port = 1666
  type = "egress"
  cidr_blocks = ["0.0.0.0/0"]
}