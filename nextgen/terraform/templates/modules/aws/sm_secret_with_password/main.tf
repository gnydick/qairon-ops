
resource "aws_secretsmanager_secret" "secret" {
  name_prefix = var.secret_nickname
}


resource "aws_secretsmanager_secret_version" "secret-stub" {
  secret_id = aws_secretsmanager_secret.secret.id
  version_stages = [
    "AWSCURRENT"]
  depends_on = [
    aws_secretsmanager_secret.secret]
  secret_string = var.password

  lifecycle {
    ignore_changes = [
      secret_string,
      version_stages]
  }
}

