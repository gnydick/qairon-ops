resource "aws_iam_role" "packer-instance-role" {
  name_prefix        = var.name
  assume_role_policy = var.assume_role_policy
}

resource "aws_iam_instance_profile" "packer-instance-profile" {
  name_prefix = var.name
  role        = aws_iam_role.packer-instance-role.name
}

resource "aws_iam_policy" "packer-instance-policy" {
  policy      = data.aws_iam_policy_document.packer-instance-policy.json
  name_prefix = "pattern-packer-instance-policy"
}

resource "aws_iam_role_policy_attachment" "packer-role-policy-attch" {
  policy_arn = aws_iam_policy.packer-instance-policy.arn
  role       = aws_iam_role.packer-instance-role.name
}

resource "aws_iam_policy" "role-policy" {
  policy      = data.aws_iam_policy_document.role-policy.json
  name_prefix = var.role_name
}


resource "aws_iam_role_policy_attachment" "policy-attachment" {
  policy_arn = aws_iam_policy.role-policy.arn
  role       = var.role_name
}


module "secrets" {
  source   = "../../../modules/aws/sm_secret"
  role_arn = aws_iam_role.packer-instance-role.arn
  secrets  = var.secrets
}