module "packer" {
  source = "../../../../../../templates/patterns/aws/packer-instance"
  name = "packer"
  policy = data.aws_iam_policy_document.packer-instance-policy.json
  secrets = var.secrets
  assume_role_policy = <<EOF
{
   "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "${local.federated_packer_role_arn}",
        "Service": "ec2.amazonaws.com"
      },
      "Action": "sts:AssumeRole",
      "Condition": {}
    }
  ]
}

EOF
  account_id = data.aws_caller_identity.current.account_id
  region = var.region

  role_name = "xaccount-ec2-ci"
}

resource "aws_licensemanager_license_configuration" "license_configuration" {
  license_counting_type    = "Socket"
  name                     = "packer-mac-license-configuration-count"
  license_count            = var.license_configuration_count
  license_count_hard_limit = true
}

module "host_resource_group" {
  source = "../../../../../../templates/modules/aws/host-resource-group"
  host_families               = ["mac1"]
  host_resource_group_name    = "jenkins-default-packer-mac"
  host_resource_stack_name    = "jenkins-default-packer-mac"
  license_configurations_arns = [aws_licensemanager_license_configuration.license_configuration.arn]
}

locals {
  federated_packer_role_arn = data.terraform_remote_state.hub.outputs.xaccount-ec2-role-arn
}
