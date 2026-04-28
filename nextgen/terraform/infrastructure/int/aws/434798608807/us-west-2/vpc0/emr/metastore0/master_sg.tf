resource "aws_security_group" "managed_master" {
  revoke_rules_on_delete = true
  vpc_id                 = local.vpc_id
  name_prefix            = "managed_master_sg-"
  description            = format("Managed Master - shared set: %s", local.cur_dir)

  # EMR will update "ingress" and "egress" so we ignore the changes here
  lifecycle {
    ignore_changes = [ingress, egress]
  }
}




