resource "aws_ec2_host" "macos_dedicated_host" {
  count             = var.builders_amount
  instance_type     = "mac1.metal"
  availability_zone = var.availability_zone
  tags              = {
    Name = "${var.builder_name_prefix}-host-${count.index}"
  }
}

resource "aws_instance" "macos_instance" {
  count = var.builders_amount

  host_id           = aws_ec2_host.macos_dedicated_host[count.index].id
  ami               = var.ami
  instance_type     = "mac1.metal"
  ebs_optimized     = true

  availability_zone           = var.availability_zone
  associate_public_ip_address = false
  subnet_id                   = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["macos_asg"][0]
  vpc_security_group_ids      = [data.terraform_remote_state.macos_builder.outputs.macos_builder_sg]

  key_name             = var.key_name
  iam_instance_profile = data.terraform_remote_state.macos_builder.outputs.macos_builder_instance_profile_name

  tags = {
    Name            = "${var.builder_name_prefix}-${count.index}"
  }

  root_block_device {
    volume_type           = "gp3"
    iops                  = 3000
    volume_size           = 1000
    throughput            = 250
    delete_on_termination = true
  }

  depends_on = [
    aws_ec2_host.macos_dedicated_host,
    data.aws_secretsmanager_secret.builder-secrets
  ]

  #TODO: temporary, should be refactored after implementation of the node self-registration
  user_data = <<EOF
    {
      "JENKINS_NODE_NAME": "${var.builder_name_prefix}-${count.index}",
      "JENKINS_NODE_SECRET_ID": "%{ if var.enable_jenkins_node_secrets }${var.builder_name_prefix}-${count.index}-agent-secret%{ else }%{ endif }"
    }
  EOF
}

module "secrets" {
  source   = "../../../../../../../../../../../../../templates/modules/aws/sm_secret"
  role_arn = data.terraform_remote_state.macos_builder.outputs.role_arn
  secrets  = var.secrets
}
