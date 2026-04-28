output "install-dot-sh" {
  value = data.template_file.install-dot-sh
}
output "amazon-cloudwatch-agent-dot-json" {
  value = data.template_file.amazon-cloudwatch-agent-dot-json
}

output "gamelift-service-role-name" {
  value = aws_iam_role.game-lift-service-role.name
}
output "gamelift-service-role-arn" {
  value = aws_iam_role.game-lift-service-role.arn
}

output "loggroup_name" {
  value = local.loggroup_name
}