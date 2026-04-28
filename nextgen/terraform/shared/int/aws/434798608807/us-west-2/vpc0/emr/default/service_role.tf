resource "aws_security_group" "managed_service_access" {
  revoke_rules_on_delete = true
  vpc_id                 = local.vpc_id
  name_prefix            = "managed-svc-access-sg-"
  description            = "EmrManagedServiceAccessSecurityGroup"

  # EMR will update "ingress" and "egress" so we ignore the changes here
  lifecycle {
    ignore_changes = [ingress, egress]
  }
}


resource "aws_security_group_rule" "managed_pri_to_serv_access" {
  security_group_id        = aws_security_group.managed_service_access.id
  from_port                = 9443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.managed_master.id
  to_port                  = 9443
  type                     = "ingress"
}

