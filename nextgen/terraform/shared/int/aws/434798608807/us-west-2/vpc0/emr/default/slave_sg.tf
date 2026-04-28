resource "aws_security_group" "managed_slave" {
  revoke_rules_on_delete = true
  vpc_id                 = local.vpc_id
  name_prefix            = "managed_slave-"
  description            = "EmrManagedSlaveSecurityGroup"

  # EMR will update "ingress" and "egress" so we ignore the changes here
  lifecycle {
    ignore_changes = [ingress, egress]
  }
}

#resource "aws_security_group_rule" "managed_slave_ingress_security_groups" {
#  for_each = var.cluster_config["slave_allowed_security_groups"]
#  description              = "Allow inbound traffic from Security Groups"
#  type                     = "ingress"
#  from_port                = 0
#  to_port                  = 65535
#  protocol                 = "tcp"
#  source_security_group_id = each.key
#  security_group_id        = aws_security_group.managed_slave.id
#}
#
#
resource "aws_security_group_rule" "managed_slave_egress" {
  description       = "Allow all egress traffic"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  ipv6_cidr_blocks  = ["::/0"]
  security_group_id = aws_security_group.managed_slave.id
}
#
#resource "aws_security_group" "slave" {
#  revoke_rules_on_delete = true
#  vpc_id                 = var.vpc_id
#  name_prefix            = "emr-slave-sg-"
#  description            = "Allow inbound traffic from Security Groups and CIDRs for slaves. Allow all outbound traffic"
#}
#
#resource "aws_security_group_rule" "slave_ingress_security_groups" {
#  for_each                 = var.cluster_config["slave_allowed_security_groups"]
#  description              = "Allow inbound traffic from Security Groups"
#  type                     = "ingress"
#  from_port                = 0
#  to_port                  = 65535
#  protocol                 = "tcp"
#  source_security_group_id = each.key
#  security_group_id        = aws_security_group.slave.id
#}
#
#resource "aws_security_group_rule" "slave_ingress_cidr_blocks" {
#  description       = "Allow inbound traffic from CIDR blocks"
#  type              = "ingress"
#  from_port         = 0
#  to_port           = 65535
#  protocol          = "tcp"
#  cidr_blocks       = var.cluster_config["slave_allowed_cidr_blocks"]
#  security_group_id = aws_security_group.slave.id
#}
#
#resource "aws_security_group_rule" "slave_egress" {
#  description       = "Allow all egress traffic"
#  type              = "egress"
#  from_port         = 0
#  to_port           = 65535
#  protocol          = "tcp"
#  cidr_blocks       = ["0.0.0.0/0"]
#  security_group_id = aws_security_group.slave.id
#}
