resource "aws_iam_role" "windows-builder-instance-role" {
  name_prefix = var.role_name
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy.json
  tags = {
    Name = var.role_name
  }
}

resource "aws_iam_instance_profile" "windows-builder-instance-profile" {
  role = aws_iam_role.windows-builder-instance-role.name
}

resource "aws_iam_policy" "windows-builder-instance-policy" {
  name_prefix = var.role_name
  policy = data.aws_iam_policy_document.windows-builder-instance-policy.json
}

resource "aws_iam_role_policy_attachment" "windows-builder-role-policy-attch" {
  policy_arn = aws_iam_policy.windows-builder-instance-policy.arn
  role = aws_iam_role.windows-builder-instance-role.name
}


resource "aws_security_group" "windows-builder-sg" {
  name_prefix = "incrbld"
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

resource "aws_security_group_rule" "winrm-in" {
  from_port = 5985
  protocol = "tcp"
  security_group_id = aws_security_group.windows-builder-sg.id
  to_port = 5986
  type = "ingress"
  source_security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
}

resource "aws_security_group_rule" "rdp-in" {
  from_port = 3389
  protocol = "tcp"
  security_group_id = aws_security_group.windows-builder-sg.id
  to_port = 3389
  type = "ingress"
  source_security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
}


resource "aws_security_group_rule" "all-eks-to-incrbuild" {
  from_port = 0
  to_port = 0
  protocol = "all"
  security_group_id = aws_security_group.windows-builder-sg.id

  type = "ingress"
  source_security_group_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
  description = "all traffic between eks and windows builders"
}


//resource "aws_security_group_rule" "windows-builder-egress" {
//  from_port = 443
//  protocol = "tcp"
//  security_group_id = aws_security_group.windows-builder-sg.id
//  to_port = 443
//  type = "egress"
//  cidr_blocks = data.terraform_remote_state.jenkins-endpoint.outputs.endpoint_subnet_cidr_blocks
//}
//
//resource "aws_security_group_rule" "windows-builder-egress-clear" {
//  from_port = 8080
//  protocol = "tcp"
//  security_group_id = aws_security_group.windows-builder-sg.id
//  to_port = 8080
//  type = "egress"
//  cidr_blocks = data.terraform_remote_state.jenkins-endpoint.outputs.endpoint_subnet_cidr_blocks
//}
//
//
//resource "aws_security_group_rule" "windows_builders-p4-outbound" {
//  security_group_id = aws_security_group.windows-builder-sg.id
//  from_port = 1666
//  protocol = "tcp"
//  to_port = 1666
//  type = "egress"
//  cidr_blocks = ["0.0.0.0/0"]
//}
//
//resource "aws_security_group_rule" "bitbucket-egress" {
//  //  TODO: Move it to infrastructure after infrastrucutre os fixed
//  from_port = 22
//  protocol = "tcp"
//  security_group_id = aws_security_group.windows-builder-sg.id
//  to_port = 22
//  type = "egress"
//  # TODO: research how to restrick to bitbucket IP only;
//  cidr_blocks = ["0.0.0.0/0"]
//}


resource "aws_security_group_rule" "all-outbound-allow" {
  from_port = 0
  to_port = 0
  protocol = "all"
  security_group_id = aws_security_group.windows-builder-sg.id
  type = "egress"
  cidr_blocks = ["0.0.0.0/0"]
  description = "allow all outbound traffic"
}

module "packer_secrets" {
  source = "../../../../../../templates/modules/aws/sm_secret"
  role_arn = aws_iam_role.windows-builder-instance-role.arn
  secrets = var.secrets
}

resource "aws_ssm_parameter" "jenkins_api_key_secret_arn"{
  name  = "jenkins_api_key_secret_arn"
  type  = "String"
  value = module.packer_secrets.secrets["jenkins_swarm_agent_api_key"]

}

data "aws_iam_policy_document" "read_ssm_for_api_key_secret_arn" {
  statement {
    effect = "Allow"
    resources = [aws_ssm_parameter.jenkins_api_key_secret_arn.arn]
    actions = ["ssm:GetParameter"]
  }
}

resource "aws_iam_role_policy" "read_ssm_policy" {
  policy = data.aws_iam_policy_document.read_ssm_for_api_key_secret_arn.json
  role   = aws_iam_role.windows-builder-instance-role.id
}

resource "aws_iam_role_policy_attachment" "builder_read_ssm" {

  policy_arn = aws_iam_policy.windows-builder-instance-policy.arn
  role       = aws_iam_role.windows-builder-instance-role.name
}
