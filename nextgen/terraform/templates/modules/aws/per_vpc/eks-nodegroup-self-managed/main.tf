resource "aws_security_group" "nodegroup-sg" {
  name_prefix = local.name
  description = "Managed by Terraform"
  vpc_id      = var.vpc_id
  tags        = {
    "kubernetes.io/cluster/${var.cluster_name}" : "owned",
    "karpenter.sh/discovery" = "True"
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "nodegroup-to-nodes-ingress" {
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  description              = "Allow node to communicate with each other"
  security_group_id        = aws_security_group.nodegroup-sg.id
  source_security_group_id = aws_security_group.nodegroup-sg.id
  type                     = "ingress"
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "nodegroup-to-world-egress" {
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  description       = "Allow nodes connect to outside world"
  security_group_id = aws_security_group.nodegroup-sg.id
  cidr_blocks       = ["0.0.0.0/0"]
  type              = "egress"
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "controlplane-to-nodegroup-ingress" {
  from_port                = 1025
  to_port                  = 65535
  protocol                 = "tcp"
  description              = "Allow worker Kubelets and pods to receive communication from the cluster control plane"
  security_group_id        = aws_security_group.nodegroup-sg.id
  source_security_group_id = var.controlplane_sg_id
  type                     = "ingress"
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "node-in-nodegroup-egress" {
  from_port                = 1025
  to_port                  = 65535
  protocol                 = "tcp"
  description              = "Allow the cluster control plane to communicate with worker Kubelet and pods"
  security_group_id        = var.controlplane_sg_id
  source_security_group_id = aws_security_group.nodegroup-sg.id
  type                     = "egress"
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "control-plane-to-nodes-kubelet-ingress" {
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  description              = "Allow pods running extension API servers on port 443 to receive communication from cluster control plane"
  security_group_id        = aws_security_group.nodegroup-sg.id
  source_security_group_id = var.controlplane_sg_id
  type                     = "ingress"
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "nodegroup-to-controlplane-egress" {
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  description              = "Allow the cluster control plane to communicate with pods running extension API servers on port 443"
  security_group_id        = var.controlplane_sg_id
  source_security_group_id = aws_security_group.nodegroup-sg.id
  type                     = "egress"
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "nodegroup-to-controlplane-ingress" {
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  description              = "Allow pods to communicate with the cluster API Server"
  security_group_id        = var.controlplane_sg_id
  source_security_group_id = aws_security_group.nodegroup-sg.id
  type                     = "ingress"
  lifecycle {
    create_before_destroy = true
  }
}


resource "aws_iam_role" "node_role" {
  name               = format("%s-node-role", local.name)
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_role_policy_attachment" "amazon_eks_worker_node_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.node_role.name
}

resource "aws_iam_role_policy_attachment" "amazon_eks_cni_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.node_role.name
}

resource "aws_iam_role_policy_attachment" "amazon_ec2_container_registry_read_only" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.node_role.name
}

# This permission would allow you to connect to WorkerInstance with SSM Session Manager
resource "aws_iam_role_policy_attachment" "amazon_ssm_managed_instance_core" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.node_role.name
}
resource "aws_iam_instance_profile" "default" {
  name = format("%s-instance-profile", local.name)
  role = aws_iam_role.node_role.name
}


data "aws_launch_template" "cluster" {
  name = aws_launch_template.cluster.name

  depends_on = [aws_launch_template.cluster]
}


resource "aws_launch_template" "cluster" {
  image_id      = var.nodegroup_config["ami"]
  instance_type = var.nodegroup_config["instance_type"]
  name          = format("%s-launch-template", local.name)
  key_name      = var.nodegroup_config["key_name"]

  ebs_optimized = true
  monitoring {
    enabled = var.nodegroup_config["monitoring"]
  }
  iam_instance_profile {
    name = aws_iam_instance_profile.default.name
  }

  block_device_mappings {
    device_name = var.nodegroup_config["block_device_name"]

    ebs {
      volume_size = var.nodegroup_config["ebs_size"]
      volume_type = var.nodegroup_config["ebs_type"]
    }

  }


  network_interfaces {
    associate_public_ip_address = var.nodegroup_config["associate_public_ip_address"]
    security_groups             = concat(var.security_group_ids, [aws_security_group.nodegroup-sg.id])
  }


  tag_specifications {
    resource_type = "instance"
    tags          = {
      Name : format("%s-node", local.name),
      "kubernetes.io/cluster/${var.cluster_name}" = "owned"
    }
  }
  lifecycle {
    create_before_destroy = true
  }

  user_data = base64encode(templatefile("${path.module}/userdata.tpl", {
    CLUSTER_DATA_AUTH = data.aws_eks_cluster.cluster.certificate_authority[0].data,
    CLUSTER_ENDPOINT  = data.aws_eks_cluster.cluster.endpoint,
    CLUSTER_NAME      = var.cluster_name,
    VPC_NAME          = var.vpc_name
    VPC_ID            = var.vpc_id
    KUBE_EXTRA_ARGS   = var.nodegroup_config["bootstrap_arguments"],
    STACK_NAME        = var.nodegroup_config["name"], AWS_REGION = var.global_strings["region"]
  }))

  depends_on = [aws_iam_role.node_role]
}


resource "aws_autoscaling_group" "nodes" {
  name                = local.name
  vpc_zone_identifier = var.subnet_ids

  desired_capacity        = var.nodegroup_config["desired_size"]
  max_size                = var.nodegroup_config["max_size"]
  min_size                = var.nodegroup_config["min_size"]
  service_linked_role_arn = ""
  lifecycle {
    create_before_destroy = true
    ignore_changes        = [
      desired_capacity
    ]
  }

  launch_template {
    id      = aws_launch_template.cluster.id
    version = aws_launch_template.cluster.latest_version
  }


  tag {
    key                 = "kubernetes.io/cluster/${var.cluster_name}"
    value               = "owned"
    propagate_at_launch = true
  }
  tag {
    key                 = "k8s.io/cluster-autoscaler/${var.cluster_name}"
    value               = "owned"
    propagate_at_launch = true
  }
  tag {
    key                 = "k8s.io/cluster-autoscaler/enabled"
    value               = "true"
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = var.nodegroup_config["tags"]
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

}
