resource "aws_security_group" "managed_master" {
  revoke_rules_on_delete = true
  vpc_id                 = local.vpc_id
  name_prefix            = "managed_master_sg-"
  description            = "EmrManagedMasterSecurityGroup"

  # EMR will update "ingress" and "egress" so we ignore the changes here
  lifecycle {
    ignore_changes = [ingress, egress]
  }
}


resource "aws_security_group_rule" "managed_master_egress" {
  description       = "Allow all egress traffic"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  ipv6_cidr_blocks  = ["::/0"]
  security_group_id = aws_security_group.managed_master.id
}
