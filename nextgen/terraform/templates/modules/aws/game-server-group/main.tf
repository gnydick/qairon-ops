resource "aws_iam_role" "gsg-role" {
  name_prefix        = format("%s-", var.name)
  assume_role_policy = <<EOF
  {
                    "Statement": [
                        {
                            "Effect": "Allow",
                            "Principal": {
                                "Service": [
                                    "gamelift.amazonaws.com",
                                    "autoscaling.amazonaws.com"
                                ]
                            },
                            "Action": [
                                "sts:AssumeRole"
                            ]
                        }
                    ]
                }
EOF

  managed_policy_arns = ["arn:aws:iam::aws:policy/GameLiftGameServerGroupPolicy"]
}

resource "aws_gamelift_game_server_group" "gsg" {
  depends_on             = [aws_launch_template.fleet-iq]
  game_server_group_name = var.game_server_group_name
  max_size               = var.max_size
  min_size               = var.min_size
  role_arn               = aws_iam_role.gsg-role.arn
  vpc_subnets            = var.subnet_ids

  auto_scaling_policy {
    target_tracking_configuration {
      target_value = var.scaling_policy_pct_utilized
    }
  }
  launch_template {
    id      = aws_launch_template.fleet-iq.id
    version = aws_launch_template.fleet-iq.latest_version
  }

  dynamic "instance_definition" {
    for_each = var.instance_defs
    content {
      instance_type     = instance_definition.value.instance_type
      weighted_capacity = instance_definition.value.weighted_capacity
    }
  }

}


resource "aws_iam_role" "node-instance-role" {
  name_prefix         = format("node-role-%s-", var.game_server_group_name)
  assume_role_policy  = <<EOF
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Service": "ec2.amazonaws.com"
            },
            "Action": "sts:AssumeRole"
        }
    ]
}
EOF
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  ]

}


resource "aws_iam_instance_profile" "gsg-instance-profile" {
  name_prefix = format("%s-", var.name)
  role        = aws_iam_role.node-instance-role.name
  tags        = {
    OrgId = var.org_id
    org_id = var.org_id
  }
}


resource "aws_launch_template" "fleet-iq" {
  name_prefix = var.game_server_group_name
  image_id    = data.aws_ami.amzlinux-eks-ami.id
  key_name    = var.key_pair_name
  monitoring {
    enabled = true
  }
  user_data = base64encode(templatefile("${path.module}/userdata.tpl",
    {
      cluster_name    = var.cluster_name
      KUBE_EXTRA_ARGS = var.kube_extra_args
    }
  ))
  vpc_security_group_ids = local.sg_ids
  tag_specifications {
    resource_type = "instance"
    tags          = merge({
      Name                                        = var.cluster_name,
      "kubernetes.io/cluster/${var.cluster_name}" = "owned",
    }, var.regional_tags)

  }


  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size = var.instance_volume_size
      encrypted   = true
      kms_key_id  = var.kms_key_arn != "" ? var.kms_key_arn : null
    }
  }
  iam_instance_profile {
    arn = aws_iam_instance_profile.gsg-instance-profile.arn
  }
}
