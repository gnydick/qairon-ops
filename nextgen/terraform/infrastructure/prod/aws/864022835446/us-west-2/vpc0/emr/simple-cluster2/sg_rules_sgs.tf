resource "aws_security_group" "primary_additional_sg" {
  for_each    = var.primary_additional_sg_groups
  name_prefix = format("prim-add-%s-%s", local.cur_dir, each.key)
  vpc_id      = local.vpc_id
}


resource "aws_security_group" "service_access" {
  name_prefix = format("service-access-%s", local.cur_dir)
  vpc_id      = local.vpc_id
}


resource "aws_security_group_rule" "managed_pri_to_serv_access" {
  security_group_id        = aws_security_group.service_access.id
  from_port                = 9443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.managed_primary.id
  to_port                  = 9443
  type                     = "ingress"
}

resource "aws_security_group" "managed_secondary" {
  name_prefix = format("secondary-managed-%s", local.cur_dir)
  vpc_id      = local.vpc_id
  lifecycle {
    ignore_changes = [ingress, egress]
  }
}
resource "aws_security_group_rule" "managed_to_primary_add_ingress" {
  count                    = length(local.prim_group_lists)
  security_group_id        = element(local.prim_group_lists, count.index)[0]
  from_port                = 0
  protocol                 = "-1"
  source_security_group_id = element(local.prim_group_lists, count.index)[1]
  to_port                  = 0
  type                     = "ingress"
}


resource "aws_security_group_rule" "managed_primary_add_egress" {
  count                    = length(local.prim_group_lists)
  security_group_id        = element(local.prim_group_lists, count.index)[0]
  from_port                = 0
  protocol                 = "-1"
  source_security_group_id = element(local.prim_group_lists, count.index)[1]
  to_port                  = 0
  type                     = "egress"
}
resource "aws_security_group" "secondary_additional_sg" {
  for_each    = var.primary_additional_sg_groups
  name_prefix = format("sec-add-%s-%s", local.cur_dir, each.key)
  vpc_id      = local.vpc_id
}
resource "aws_security_group_rule" "managed_secondary_add_ingress" {
  count                    = length(local.second_group_lists)
  security_group_id        = element(local.second_group_lists, count.index)[0]
  from_port                = 0
  protocol                 = "-1"
  source_security_group_id = element(local.second_group_lists, count.index)[1]
  to_port                  = 0
  type                     = "ingress"
}

resource "aws_security_group_rule" "managed_secondary_add_egress" {
  count                    = length(local.second_group_lists)
  security_group_id        = element(local.second_group_lists, count.index)[0]
  from_port                = 0
  protocol                 = "-1"
  source_security_group_id = element(local.second_group_lists, count.index)[1]
  to_port                  = 0
  type                     = "egress"
}
