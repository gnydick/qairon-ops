#TODO: temporary, should be removed after implementation of the node self-registration

data "aws_iam_policy_document" "secret-access" {
  count = var.enable_jenkins_node_secrets ? 1 : 0
  statement {
    effect    = "Allow"
    actions   = ["SecretsManager:GetSecretValue"]
    resources = ["*"]
    principals {
      identifiers = [data.terraform_remote_state.macos_builder.outputs.role_arn]
      type        = "AWS"
    }
  }
}

#TODO: temporary, should be removed after implementation of the node self-registration
data "aws_secretsmanager_secret" "builder-secrets" {
  count = var.enable_jenkins_node_secrets ? var.builders_amount : 0
  name  = "${var.builder_name_prefix}-${count.index}-agent-secret"
}

#TODO: temporary, should be removed after implementation of the node self-registration
resource "aws_secretsmanager_secret_policy" "read-only-access" {
  count      = var.enable_jenkins_node_secrets ? var.builders_amount : 0
  policy     = data.aws_iam_policy_document.secret-access[0].json
  secret_arn = data.aws_secretsmanager_secret.builder-secrets[count.index].arn
}
