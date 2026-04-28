data "aws_iam_policy_document" "ecr_login" {
  statement {
    actions = [
      "ecr:GetAuthorizationToken"
    ]
    effect = "Allow"

    resources = [
      "*"
    ]
  }
}

resource "aws_iam_policy" "ecr-login" {
  name = "ecr-login"
  policy = data.aws_iam_policy_document.ecr_login.json
}

resource "aws_iam_role_policy_attachment" "ecr-login" {
  policy_arn = aws_iam_policy.ecr-login.arn
  role = data.terraform_remote_state.mock-hub.outputs.mock-hub-role-name
}
