data "aws_iam_policy_document" "role-policy" {
  statement {
    effect = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = [
      aws_iam_role.packer-instance-role.arn]
  }
}




data "aws_iam_policy_document" "packer-instance-policy" {
  version = "2012-10-17"
  statement {
    effect = "Allow"
    actions = [
      "ec2:Describe*",
      "ec2:CreateKeyPair",
      "ec2:DeleteKeyPair",
      "ec2:CreateImage",
      "ec2:DescribeKeyPairs",
      "ec2:CreateSecurityGroup",
      "iam:GetInstanceProfile",
      "iam:ListInstanceProfiles",
      "ec2:CreateTags"
    ]
    resources = [
      "*"]
  }



  statement {
    effect = "Allow"
    actions = [
      "ec2:StartInstances",
      "ec2:StopInstances",
      "ec2:RebootInstances",
      "ec2:TerminateInstances",
      "ec2:ModifyInstanceAttribute",
      "ec2:GetPasswordData",
      "ec2:AttachVolume",
      "ec2:DetachVolume",
      "ec2:CreateSnapshot",
      "ec2:DeleteSnapshot",
      "ec2:AuthorizeSecurityGroup*",
      "ec2:RevokeSecurityGroup*"
    ]
    resources = [
      "arn:aws:ec2:${var.region}:${var.account_id}:instance/*"
    ]
    condition {
      test = "StringEquals"
      values = [
        aws_iam_instance_profile.packer-instance-profile.name]
      variable = "ec2:InstanceProfile"
    }
  }

  statement {
    effect = "Allow"
    actions = [
      "ec2:RunInstances"
    ]
    resources = [
      "arn:aws:ec2:${var.region}:${var.account_id}:instance/*"
    ]
    condition {
      test = "StringEquals"
      values = [
        aws_iam_instance_profile.packer-instance-profile.name]
      variable = "ec2:InstanceProfile"
    }
  }

  statement {
    effect = "Allow"
    actions = [
      "ec2:RunInstances"
    ]
    resources = [
      "arn:aws:ec2:${var.region}:${var.account_id}:instance/*"
    ]
    condition {
      test = "StringEquals"
      values = [
        aws_iam_instance_profile.packer-instance-profile.name]
      variable = "ec2:InstanceProfile"
    }
  }

  statement {
    effect = "Allow"
    actions = [
      "ec2:RunInstances"
    ]
    resources = [
      "arn:aws:ec2:${var.region}:${var.account_id}:subnet/*"
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "ec2:RunInstances"
    ]
    resources = [
      "arn:aws:ec2:${var.region}:${var.account_id}:volume/*",
      "arn:aws:ec2:${var.region}:${var.account_id}:image/*",
      "arn:aws:ec2:${var.region}:${var.account_id}:snapshot/*",
      "arn:aws:ec2:${var.region}:${var.account_id}:network-interface/*",
      "arn:aws:ec2:${var.region}:${var.account_id}:key-pair/*",
      "arn:aws:ec2:${var.region}:${var.account_id}:security-group/*"
    ]
  }

}

