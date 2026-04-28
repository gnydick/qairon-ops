resource "aws_iam_role" "macos-builder-instance-role" {
  name_prefix = var.role_name
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy.json
  tags = {
    Name = var.role_name
  }
}

resource "aws_iam_instance_profile" "macos-builder-instance-profile" {
  role = aws_iam_role.macos-builder-instance-role.name
}

resource "aws_iam_policy" "macos-builder-instance-policy" {
  name_prefix = var.role_name
  policy = data.aws_iam_policy_document.macos-builder-instance-policy.json
}

resource "aws_iam_role_policy_attachment" "macos-builder-role-policy-attch" {
  policy_arn = aws_iam_policy.macos-builder-instance-policy.arn
  role = aws_iam_role.macos-builder-instance-role.name
}

//TODO: dynamic blocks for ingress rules
resource "aws_security_group" "macos-builder-sg" {
  name_prefix = "macos-builder"
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

resource "aws_security_group_rule" "ssh-in" {
  from_port = 22
  protocol = "tcp"
  security_group_id = aws_security_group.macos-builder-sg.id
  to_port = 22
  type = "ingress"
  source_security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
}

resource "aws_security_group_rule" "ard-tcp-in" {
  from_port = 3283
  protocol = "tcp"
  security_group_id = aws_security_group.macos-builder-sg.id
  to_port = 3283
  type = "ingress"
  source_security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
  description = "TCP for ARD (ARD version gte 2.0)"
}

resource "aws_security_group_rule" "ard-udp-in" {
  from_port = 3283
  protocol = "udp"
  security_group_id = aws_security_group.macos-builder-sg.id
  to_port = 3283
  type = "ingress"
  source_security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
  description = "UDP for ARD (ARD version gte 2.0)"
}

resource "aws_security_group_rule" "ard-2-tcp-in" {
  from_port = 5900
  protocol = "tcp"
  security_group_id = aws_security_group.macos-builder-sg.id
  to_port = 5900
  type = "ingress"
  source_security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
  description = "TCP for ARD (ARD version lt 2.0)"
}

resource "aws_security_group_rule" "ard-2-udp-in" {
  from_port = 5900
  protocol = "udp"
  security_group_id = aws_security_group.macos-builder-sg.id
  to_port = 5900
  type = "ingress"
  source_security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
  description = "UDP for ARD (ARD version lt 2.0)"
}

resource "aws_security_group_rule" "all-eks-to-macos-builder" {
  from_port = 0
  to_port = 0
  protocol = "all"
  security_group_id = aws_security_group.macos-builder-sg.id
  type = "ingress"
  source_security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
  description = "all traffic between eks and macos builders"
}

//resource "aws_security_group_rule" "jenkins-endpoint-egress" {
//  from_port = 8080
//  protocol = "tcp"
//  security_group_id = aws_security_group.macos-builder-sg.id
//  to_port = 8080
//  type = "egress"
//  cidr_blocks =  data.terraform_remote_state.jenkins-endpoint.outputs.endpoint_subnet_cidr_blocks
//}
//
//resource "aws_security_group_rule" "macos-builder-egress" {
//  from_port = 443
//  protocol = "tcp"
//  security_group_id = aws_security_group.macos-builder-sg.id
//  to_port = 443
//  type = "egress"
//  cidr_blocks = data.terraform_remote_state.jenkins-endpoint.outputs.endpoint_subnet_cidr_blocks
//}
//
//resource "aws_security_group_rule" "jenkins-egress" {
//  from_port = 8080
//  protocol = "tcp"
//  security_group_id = aws_security_group.macos-builder-sg.id
//  to_port = 8080
//  type = "egress"
//  cidr_blocks = data.terraform_remote_state.vpc.outputs.private_subnet_cidrs["vpc0"]["eks_nodes"]
//}
//
//resource "aws_security_group_rule" "macos-builder-p4-outbound" {
//  security_group_id = aws_security_group.macos-builder-sg.id
//  from_port = 1666
//  protocol = "tcp"
//  to_port = 1666
//  type = "egress"
//  cidr_blocks = ["0.0.0.0/0"]
//
//}
//
//resource "aws_security_group_rule" "macos-builder-http-outbound" {
//  security_group_id = aws_security_group.macos-builder-sg.id
//  from_port = 80
//  protocol = "tcp"
//  to_port = 80
//  type = "egress"
//  cidr_blocks = ["0.0.0.0/0"]
//}
//
//resource "aws_security_group_rule" "macos-builder-https-outbound" {
//  security_group_id = aws_security_group.macos-builder-sg.id
//  from_port = 443
//  protocol = "tcp"
//  to_port = 443
//  type = "egress"
//  cidr_blocks = ["0.0.0.0/0"]
//}
//
//#TODO: connect with the Qairon endpoint sg
//resource "aws_security_group_rule" "qairon-out" {
//  cidr_blocks = ["0.0.0.0/0"]
//  from_port = 5001
//  protocol = "tcp"
//  security_group_id = aws_security_group.macos-builder-sg.id
//  to_port = 5001
//  type = "egress"
//  description = "Qairon (infra)"
//}

resource "aws_security_group_rule" "all-outbound-allow" {
  from_port = 0
  to_port = 0
  protocol = "all"
  security_group_id = aws_security_group.macos-builder-sg.id
  type = "egress"
  cidr_blocks = ["0.0.0.0/0"]
  description = "allow all outbound traffic"
}

module "secrets" {
  source = "../../../../../../templates/modules/aws/sm_secret"
  role_arn = aws_iam_role.macos-builder-instance-role.arn
  secrets = var.secrets
}

# macos license management configuration and dedicated host resource group
resource "aws_licensemanager_license_configuration" "license_configuration" {
  license_counting_type    = "Socket"
  name                     = "macos-builder-license-configuration-count"
  license_count            = var.license_configuration_count
  license_count_hard_limit = true
}

module "host_resource_group" {
  source = "../../../../../../templates/modules/aws/host-resource-group"
  host_families               = ["mac1"]
  host_resource_group_name    = "macos-builder-host-resource-group"
  host_resource_stack_name    = "jenkins-default-macos-builder"
  license_configurations_arns = [aws_licensemanager_license_configuration.license_configuration.arn]
}