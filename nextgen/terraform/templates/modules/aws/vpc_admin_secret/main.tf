################################################################################################################
# This module will be used for storing master-passwords for services like RDS,Opensearch and etc.
# This module is having policy that only user with AdminAccess can read this secret.
################################################################################################################
resource "aws_secretsmanager_secret" "vpc_admin_secret" {
  for_each = var.secrets
  name_prefix = each.value
}

resource "aws_secretsmanager_secret_version" "secret-stub" {
  for_each = var.secrets
  secret_id = aws_secretsmanager_secret.vpc_admin_secret[each.key].id
  version_stages = [
    "AWSCURRENT"]
  depends_on = [
    aws_secretsmanager_secret.vpc_admin_secret]
  secret_string = "<EMPTY>"

  lifecycle {
    ignore_changes = [
      secret_string,
      version_stages]
  }
}

resource "aws_secretsmanager_secret_policy" "admin-only-access" {
  for_each = var.secrets
  policy = data.aws_iam_policy_document.vpc_admin_secret.json
  secret_arn = aws_secretsmanager_secret.vpc_admin_secret[each.key].arn
}