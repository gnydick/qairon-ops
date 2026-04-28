data "template_file" "helix_user_data" {
  template = file("${path.module}/user_data/helix.sh")
  vars     = {
    Prefix                 = "helix-"
    Environment            = var.environment
    DepotContentSnapshotID = ""
    SNSAlertTopicARN       = aws_sns_topic.system-alerts-topic.arn
    P4DAuthID              = "ESP-AWS"
    CaseSensitivity        = var.case_sensitivity
    PreUserData            = ""
    PostUserData           = ""
    SwarmIP                = aws_eip.swarm_eip.public_ip
    DepotDevice            = "/dev/sdf"
    LogDevice              = "/dev/sdg"
    MetadataDevice         = "/dev/sdh"
  }
}


resource "aws_launch_template" "helix-lt" {
  instance_type = var.p4d_instance_type
  image_id      = local.ami_map[var.region]
  key_name      = var.key_pair_name
  iam_instance_profile {
    name = aws_iam_instance_profile.p4d-iam-profile.name
  }

  user_data = base64encode(data.template_file.helix_user_data.rendered)

  dynamic "block_device_mappings" {
    for_each = var.volumes["helix"]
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
    security_groups = [aws_security_group.helix-sg.id]
    private_ip_address = "10.0.2.151"
  }
  tags = {
    Name = "helix"
  }
}

resource "aws_eip_association" "helix-eip-assoc" {
  allocation_id = aws_eip.helix_eip.allocation_id
  instance_id   = aws_instance.helix-instace.id
}

resource "aws_instance" "helix-instace" {
  iam_instance_profile = aws_iam_instance_profile.p4d-iam-profile.name
  depends_on = [aws_eip.helix_eip, aws_eip.swarm_eip, aws_launch_template.helix-lt]
  launch_template {
    id      = aws_launch_template.helix-lt.id
    version = aws_launch_template.helix-lt.latest_version
  }



  tags = {
    Name = "helix"
  }

}
