output "install-dot-sh" {
  value = data.template_file.install-dot-sh
}
output "amazon-cloudwatch-agent-dot-json" {
  value = data.template_file.amazon-cloudwatch-agent-dot-json
}


output "loggroup_name" {
  value = local.loggroup_name
}