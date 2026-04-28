resource "aws_iam_role" "game-lift-service-role" {
  name_prefix               = format("GameLiftServiceRole-%s", var.fleet_name)
  assume_role_policy = <<EOT
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "",
      "Effect": "Allow",
      "Principal": {
        "Service": "gamelift.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOT
}

resource "aws_iam_role_policy_attachment" "gamelift-server-role-policies" {
  for_each   = local.policies
  policy_arn = each.value
  role       = aws_iam_role.game-lift-service-role.name
}


resource "aws_ssm_parameter" "cloudwatch-agent-config" {
  name  = format("/%s/amazon-cloudwatch-agent.json", var.deployment_path)
  type  = "String"
  value = data.template_file.amazon-cloudwatch-agent-dot-json.rendered
}


resource "aws_ssm_parameter" "install-dot-sh" {
  depends_on = [aws_ssm_parameter.cloudwatch-agent-config]
  name  = format("/%s/install.sh", var.deployment_path)
  type  = "String"
  value = data.template_file.install-dot-sh.rendered
}

data "aws_iam_policy_document" "pass-role-to-gamelift-policy-doc" {
  statement {
    effect  = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = [aws_iam_role.game-lift-service-role.arn]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = [
        "gamelift.amazonaws.com"
      ]
    }
  }
}

resource "aws_iam_policy" "pass-role-to-gamelift-policy" {
  policy = data.aws_iam_policy_document.pass-role-to-gamelift-policy-doc.json
}

resource "aws_iam_role_policy_attachment" "pass-role-policy-attachment" {
  policy_arn = aws_iam_policy.pass-role-to-gamelift-policy.arn
  role       = var.xaccount_role_name
}

resource "aws_iam_role_policy_attachment" "pass-role-policy-attachment-for-instance" {
  policy_arn = aws_iam_policy.pass-role-to-gamelift-policy.arn
  role       = aws_iam_role.game-lift-service-role.name
}
