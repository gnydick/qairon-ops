resource "aws_secretsmanager_secret" "jenkins-api-key" {
  name_prefix = "jenkins-api-key"
  kms_key_id = aws_kms_key.automation-key.id
}

resource "aws_kms_key" "automation-key" {
  description = "key to decrypt automation secrets"
  enable_key_rotation = true
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
}

resource "aws_kms_alias" "automation-key-alias" {
  target_key_id = aws_kms_key.automation-key.id
  name = "alias/jenkins-infra-vpc0-infra0"
}


module "jenkins-secrets" {
  source = "../../../../../../../../../../../../../templates/modules/aws/custom_kms_sm_secret"
  secrets = var.secrets
  role_arn = data.aws_iam_role.xaccount-eks-ci-role.arn
  kms_key_id = aws_kms_key.automation-key.id
}

data "aws_iam_role" "xaccount-eks-ci-role" {
  name = "xaccount-eks-ci"
}