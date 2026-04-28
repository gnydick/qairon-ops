resource "aws_cloudwatch_log_group" "log_groups" {
  name = var.name
  retention_in_days = var.retention
}
