data "aws_caller_identity" "core-lib" {
}


data "template_file" "amazon-cloudwatch-agent-dot-json" {

  template = file(format("%s/amazon-cloudwatch-agent.json", path.module))
  vars = {
    role = aws_iam_role.game-lift-service-role.arn
    log_group_name = local.loggroup_name
    deployment_path = var.deployment_path
  }
}

data "template_file" "install-dot-sh" {
  template = file(format("%s/install.sh", path.module))
  vars = {
    role = aws_iam_role.game-lift-service-role.arn
    amazon-cloudwatch-agent-dot-json = format("/%s/amazon-cloudwatch-agent.json", var.deployment_path)
  }
}
