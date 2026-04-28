resource "aws_iam_service_linked_role" "default" {
  aws_service_name = "es.amazonaws.com"
}

resource "aws_opensearch_domain" "default" {
  depends_on     = [aws_iam_service_linked_role.default]
  domain_name    = var.domain_name
  engine_version = var.engine_version


  dynamic "cluster_config" {
    for_each = var.cluster_config == null ? [] : [var.cluster_config]
    content {
      instance_type            = cluster_config.value.instance_type
      instance_count           = cluster_config.value.instance_count
      dedicated_master_enabled = cluster_config.value.dedicated_master_enabled
      dedicated_master_type    = cluster_config.value.dedicated_master_type
      dedicated_master_count   = cluster_config.value.dedicated_master_count
    }
  }

  ebs_options {
    ebs_enabled = var.ebs_enabled
    volume_size = var.volume_size
    volume_type = var.volume_type
  }

  vpc_options {
    subnet_ids         = var.private_subnets_ids
    security_group_ids = [aws_security_group.opensearch-sg.id]
  }

  access_policies = var.access_policy
  tags            = var.tags
}


resource "aws_security_group" "opensearch-sg" {
  name_prefix = var.domain_name
  description = "Managed by Terraform"
  vpc_id      = var.vpc_id
  tags        = var.tags
}

resource "aws_security_group_rule" "os-sg-ingress" {
  description       = "OpenSearch ingress to allow traffic from allowed Cidr block"
  protocol          = "tcp"
  security_group_id = aws_security_group.opensearch-sg.id
  cidr_blocks       = var.allowed_cidr_blocks_ingress
  from_port         = 443
  to_port           = 443
  type              = "ingress"
}

resource "aws_security_group_rule" "same_group_ingress" {
  source_security_group_id = aws_security_group.opensearch-sg.id
  description              = "hosts allowed to reach each other"
  from_port                = 0
  protocol                 = "all"
  security_group_id        = aws_security_group.opensearch-sg.id
  to_port                  = 0
  type                     = "ingress"
  depends_on               = [
    aws_security_group.opensearch-sg
  ]
}

resource "aws_security_group_rule" "same_group_egress" {
  source_security_group_id = aws_security_group.opensearch-sg.id
  description              = "hosts allowed to reach each other"
  from_port                = 0
  protocol                 = "all"
  security_group_id        = aws_security_group.opensearch-sg.id
  to_port                  = 0
  type                     = "egress"
  depends_on               = [aws_security_group.opensearch-sg]
}

