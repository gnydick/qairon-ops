// Don't want to launch this yet

resource "aws_instance" "incredibuild-cicd" {
  count = var.builder_config["builders"]
  ami = var.builder_config["ami"]
  instance_type = var.builder_config["instance_type"]
  associate_public_ip_address = false
  subnet_id = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["windows_asg"][count.index]
  key_name = var.key_name
  iam_instance_profile = data.terraform_remote_state.windows_builder.outputs.instance_profile
  vpc_security_group_ids = [data.terraform_remote_state.windows_builder.outputs.windows_builder_sg]

  root_block_device {
    volume_type           = "gp3"
    iops                  = 3000
    volume_size           = var.builder_config["volume_size"]
    throughput            = 250
    delete_on_termination = true
  }

  tags = merge({
    Name = format("%s-%d", var.builder_type, count.index)
  }, var.builder_config["tags"])
}

