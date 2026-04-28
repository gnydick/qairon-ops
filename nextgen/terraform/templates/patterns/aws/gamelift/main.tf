resource "aws_iam_role" "game-lift-service-roles" {
  for_each           = var.orgs
  name               = format("GameLiftServiceRole-%s", each.key)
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

# spoke policy

data "aws_iam_policy_document" "pass-role-to-gamelift" {


  for_each = var.orgs

  statement {
    effect  = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = [aws_iam_role.game-lift-service-roles[each.key].arn]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = [
        "gamelift.amazonaws.com"
      ]
    }
  }
}

resource "aws_iam_policy" "pass-role-to-gamelift" {
  for_each = var.orgs
  policy   = data.aws_iam_policy_document.pass-role-to-gamelift[each.key].json
}


resource "aws_iam_role_policy_attachment" "pass-role-to-gamelift" {
  for_each   = var.orgs
  policy_arn = aws_iam_policy.pass-role-to-gamelift[each.key].arn
  role       = var.spoke_role
}


# gamelift service role policy

resource "aws_iam_role_policy_attachment" "gamelift-server-role-policies" {
  depends_on = [aws_iam_role.game-lift-service-roles]
  for_each   = {for entry in local.roles_policies : "${entry.role_name}.${entry.policy_arn}" => entry}

  policy_arn = each.value.policy_arn
  role       = each.value.role_name
}

resource "aws_secretsmanager_secret" "dd-api-key" {
  name_prefix = "dd-api-key"
}

resource "aws_secretsmanager_secret_version" "dd-api-key" {
  secret_id      = aws_secretsmanager_secret.dd-api-key.id
  version_stages = [
    "AWSCURRENT"
  ]
  depends_on = [
    aws_secretsmanager_secret.dd-api-key
  ]
  secret_string = "<EMPTY>"

  lifecycle {
    ignore_changes = [
      secret_string,
      version_stages
    ]
  }
}

module "datadog_forwarder" {
  depends_on = [
    aws_cloudwatch_log_group.log_groups,
    aws_secretsmanager_secret_version.dd-api-key
  ]
  source         = "../../../modules/aws/datadog/kinesis-log-streamer"
  global_maps    = var.global_maps
  global_strings = var.global_strings
  secret_id      = aws_secretsmanager_secret.dd-api-key.arn
  failed_prefix  = var.failed_prefix
  tags           = jsonencode(local.heavy_tags)
  log_tags       = jsonencode(local.log_tags)
  log_groups     = local.log_group_names
  log_source     = var.loggroup_name
}

resource "aws_cloudwatch_log_group" "log_groups" {
  for_each          = local.log_group_names
  name              = each.key
  retention_in_days = 90
}
