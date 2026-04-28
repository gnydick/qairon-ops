resource "random_password" "p4-master-password" {
  length  = 32
  special = true
}


data "template_file" "swarm_user_data" {
  template = file("${path.module}/user_data/swarm.sh")
  vars     = {
    Prefix                     = "swarm-"
    Environment                = var.environment
    SwarmPublicIpAddress       = aws_eip.swarm_eip.public_ip
    PerforceMasterIP           = aws_eip.helix_eip.public_ip
    PreUserData                = ""
    PostUserData               = ""
    PerforceMasterRootPassword = random_password.p4-master-password.result
  }
}
resource "aws_launch_template" "swarm-lt" {
  instance_type = var.p4d_instance_type
  image_id      = local.ami_map[var.region]
  key_name      = var.key_pair_name
  iam_instance_profile {
    arn = aws_iam_instance_profile.p4d-iam-profile.arn
  }


  user_data = base64encode(data.template_file.swarm_user_data.rendered)

  dynamic "block_device_mappings" {
    for_each = var.volumes["swarm"]
    content {
      device_name = block_device_mappings.value["device_name"]
      ebs {
        encrypted   = block_device_mappings.value["encrypted"]
        volume_size = block_device_mappings.value["volume_size"]
        throughput  = block_device_mappings.value["throughput"]
        iops        = block_device_mappings.value["iops"]
        volume_type = block_device_mappings.value["volume_type"]
      }
    }
  }

  network_interfaces {
    subnet_id       = var.p4d_public_subnet0id
    security_groups = [aws_security_group.swarm-sg.id]
  }
}

resource "aws_eip_association" "swarm-eip-assoc" {
  allocation_id = aws_eip.swarm_eip.allocation_id
  instance_id   = aws_instance.swarm-instace.id
}

resource "aws_instance" "swarm-instace" {
  depends_on = [aws_eip.helix_eip, aws_eip.swarm_eip, aws_launch_template.swarm-lt]
  launch_template {
    id      = aws_launch_template.swarm-lt.id
    version = aws_launch_template.swarm-lt.latest_version
  }
  tags = {
    Name = "swarm"
  }
}