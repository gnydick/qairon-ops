data "aws_iam_policy_document" "secret-access" {
  statement {
    effect = "Allow"
    actions = ["SecretsManager:GetSecretValue"]
    principals {
      identifiers = [var.role_arn]
      type = "AWS"
    }
    resources = ["*"]
  }
}