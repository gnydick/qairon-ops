resource "aws_security_group" "additional_sgs" {
  for_each    = var.sgs
  name_prefix = format("prim-add-%s-%s-%s", var.cur_dir, var.group, each.key)
  vpc_id = var.vpc_id
}

