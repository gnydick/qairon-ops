resource "aws_secretsmanager_secret" "service-secrets" {
  for_each = var.secrets
  name = each.value
  tags = var.tags
}


resource "aws_secretsmanager_secret_version" "secret-stub" {
  for_each = var.secrets
  secret_id = aws_secretsmanager_secret.service-secrets[each.key].id
  version_stages = [
    "AWSCURRENT"]
  depends_on = [
    aws_secretsmanager_secret.service-secrets]
  secret_string = "<EMPTY>"

  lifecycle {
    ignore_changes = [
      secret_string,
      version_stages]
  }
}

resource "aws_secretsmanager_secret_policy" "read-only-access" {
  for_each = var.secrets
  policy = data.aws_iam_policy_document.secret-access.json
  secret_arn = aws_secretsmanager_secret.service-secrets[each.key].arn
}