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


