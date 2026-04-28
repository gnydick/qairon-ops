data "aws_iam_policy_document" "vpc_admin_secret" {
  statement {
    effect = "Allow"
    actions = ["SecretsManager:*"]
    principals {
      identifiers = ["*"]
      type = "*"
    }
    condition {
      test     = "ArnEquals"
      variable = "aws:PrincipalArn"
      values = [
        var.role_arn,
      ]
    }
    resources = ["*"]
  }
}