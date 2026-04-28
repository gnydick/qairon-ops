resource "aws_security_group" "managed_slave" {
  revoke_rules_on_delete = true
  vpc_id                 = local.vpc_id
  name_prefix            = "managed_slave_sg-"
  description            = format("Managed Slave - shared set: %s", local.cur_dir)

  # EMR will update "ingress" and "egress" so we ignore the changes here
  lifecycle {
    ignore_changes = [ingress, egress]
  }
}
