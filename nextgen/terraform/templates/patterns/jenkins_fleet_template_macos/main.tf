resource "aws_security_group" "sg" {
  name_prefix = "hand-build-swarm-sg"
  vpc_id      = var.vpc_id
}

resource "aws_security_group_rule" "access-from-cidr" {
  from_port         = 0
  protocol          = "all"
  security_group_id = aws_security_group.sg.id
  to_port           = 0
  type              = "ingress"
  cidr_blocks       = [var.cidr]
}

resource "aws_security_group_rule" "access-to-cidr" {
  from_port         = 0
  protocol          = "all"
  security_group_id = aws_security_group.sg.id
  to_port           = 0
  type              = "egress"
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "access-from-eks-nodes" {
  from_port                = 0
  to_port                  = 0
  protocol                 = "all"
  security_group_id        = aws_security_group.sg.id
  source_security_group_id = var.eks_sg
  type                     = "ingress"
}

resource "aws_security_group_rule" "access-to-eks-nodes" {
  from_port                = 0
  to_port                  = 0
  protocol                 = "all"
  security_group_id        = aws_security_group.sg.id
  type                     = "egress"
  source_security_group_id = var.eks_sg
}

resource "aws_launch_template" "lt" {
  name            = var.fleet_config["lt_name"]
  ebs_optimized   = false
  default_version = var.fleet_config["launch_template_in_use"]


  maintenance_options {
    auto_recovery = "default"
  }


  iam_instance_profile {
    arn = var.fleet_config["instance_profile"]
  }

  network_interfaces {
    associate_public_ip_address = false
    delete_on_termination       = true
    device_index                = 0
    security_groups             = [aws_security_group.sg.id]
  }

  private_dns_name_options {
    enable_resource_name_dns_a_record    = false
    enable_resource_name_dns_aaaa_record = false
    hostname_type                        = "resource-name"
  }

  image_id      = var.fleet_config["ami"]
  instance_type = var.fleet_config["instance_type"]
  key_name      = var.fleet_config["key_name"]

  monitoring {
    enabled = true
  }
  placement {
    tenancy = "host"
    host_resource_group_arn =  var.fleet_config["resource_group_arn"]
  }

  license_specification {
    license_configuration_arn = var.fleet_config["license_arn"]
  }

  disable_api_termination = false

  capacity_reservation_specification {
    capacity_reservation_preference = "open"
  }

  metadata_options {
    http_tokens                 = "optional"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
    http_protocol_ipv6          = "disabled"
  }

  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      encrypted             = false
      delete_on_termination = true
      iops                  = 3000
      snapshot_id           = var.fleet_config["snapshot_id"]
      volume_size           = var.fleet_config["volume_size"]
      volume_type           = var.fleet_config["volume_type"]
      throughput            = var.fleet_config["throughput"]
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags          = var.regional_tags
  }

}


resource "aws_autoscaling_group" "asg" {
  name_prefix           = format("%s-", var.fleet_config["asg_name"])
  max_size              = var.fleet_config["max_size"]
  min_size              = var.fleet_config["min_size"]
  desired_capacity      = var.fleet_config["desired"]
  protect_from_scale_in = false
  launch_template {
    id      = aws_launch_template.lt.id
    version = var.fleet_config["launch_template_in_use"]
  }
  enabled_metrics = [
    "GroupAndWarmPoolDesiredCapacity",
    "GroupAndWarmPoolTotalCapacity",
    "GroupDesiredCapacity",
    "GroupInServiceCapacity",
    "GroupInServiceInstances",
    "GroupMaxSize",
    "GroupMinSize",
    "GroupPendingCapacity",
    "GroupPendingInstances",
    "GroupStandbyCapacity",
    "GroupStandbyInstances",
    "GroupTerminatingCapacity",
    "GroupTerminatingInstances",
    "GroupTotalCapacity",
    "GroupTotalInstances",
    "WarmPoolDesiredCapacity",
    "WarmPoolMinSize",
    "WarmPoolPendingCapacity",
    "WarmPoolTerminatingCapacity",
    "WarmPoolTotalCapacity",
    "WarmPoolWarmedCapacity",
  ]

  vpc_zone_identifier = var.subnets
}


resource "aws_iam_role" "role" {
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "spotfleet.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "fleet_role_policy" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2SpotFleetTaggingRole"
  role       = aws_iam_role.role.name
}
