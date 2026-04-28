resource "random_id" "sg_suffix" {
  byte_length = 6
}

resource "aws_security_group" "additional_master_sg" {
  count       = 2
  vpc_id      = local.vpc_id
  description = format("additional_master_sg_%s_%s", count.index, random_id.sg_suffix.id)
  name        = format("additional_master_sg_%s_%s", count.index, random_id.sg_suffix.id)
  tags        = {
    Name : format("additional_master_sg_%s_%s", count.index, random_id.sg_suffix.id)
  }
}
resource "aws_security_group" "additional_slave_sg" {
  count       = 2
  vpc_id      = local.vpc_id
  description = format("additional_slave_sg_%s_%s", count.index, random_id.sg_suffix.id)
  name        = format("additional_slave_sg_%s_%s", count.index, random_id.sg_suffix.id)
  tags        = {
    Name : format("additional_slave_sg_%s_%s", count.index, random_id.sg_suffix.id)
  }
}


resource "aws_security_group_rule" "additional_master_priv_alb_ingress" {
  count             = length(aws_security_group.additional_master_sg.*.id)
  description       = "Additional master priv_alb ingress"
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = -1
  security_group_id = element(aws_security_group.additional_master_sg.*.id, count.index)
  cidr_blocks       = local.priv_alb_cidrs
}

# ----------- per group self access --

resource "aws_security_group_rule" "additional_master_self_access_ingress" {
  for_each = {
    for s in setproduct(aws_security_group.additional_master_sg.*.id, aws_security_group.additional_master_sg.*.id) :
    "${s[0]}-${s[1]}" =>
    s
  }
  description              = "Additional master self ingress"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = -1
  security_group_id        = each.value[1]
  source_security_group_id = each.value[0]
}

resource "aws_security_group_rule" "additional_master_self_access_egress" {
  for_each = {
    for s in setproduct(aws_security_group.additional_master_sg.*.id, aws_security_group.additional_master_sg.*.id) :
    "${s[0]}-${s[1]}" =>
    s
  }
  description              = "Additional master self egress"
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = -1
  security_group_id        = each.value[1]
  source_security_group_id = each.value[0]
}

resource "aws_security_group_rule" "additional_slave_self_access_ingress" {
  for_each = {
    for s in setproduct(aws_security_group.additional_slave_sg.*.id, aws_security_group.additional_slave_sg.*.id) :
    "${s[0]}-${s[1]}" =>
    s
  }
  description              = "Additional slave self ingress"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = -1
  security_group_id        = each.value[1]
  source_security_group_id = each.value[0]
}

resource "aws_security_group_rule" "additional_slave_self_access_egress" {
  for_each = {
    for s in setproduct(aws_security_group.additional_slave_sg.*.id, aws_security_group.additional_slave_sg.*.id) :
    "${s[0]}-${s[1]}" =>
    s
  }
  description              = "Additional slave self egress"
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = -1
  security_group_id        = each.value[1]
  source_security_group_id = each.value[0]
}

# ------------ external private access ----
#
resource "aws_security_group_rule" "additional_master_access_ingress" {
  for_each = {
    for s in setproduct(local.emr_accessor_sg_ids, aws_security_group.additional_master_sg.*.id) :
    "${s[0]}-${s[1]}" =>
    s
  }
  description              = "Additional master external private ingress"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = -1
  security_group_id        = each.value[1]
  source_security_group_id = each.value[0]
}

resource "aws_security_group_rule" "additional_master_access_egress" {
  for_each = {
    for s in setproduct(local.emr_accessor_sg_ids, aws_security_group.additional_master_sg.*.id) :
    "${s[0]}-${s[1]}" =>
    s
  }
  description              = "Additional master external private egress"
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = -1
  security_group_id        = each.value[1]
  source_security_group_id = each.value[0]
}

resource "aws_security_group_rule" "additional_slave_access_ingress" {
  for_each = {
    for s in setproduct(local.emr_accessor_sg_ids, aws_security_group.additional_slave_sg.*.id) :
    "${s[0]}-${s[1]}" =>
    s
  }
  description              = "Additional slave external private ingress"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = -1
  security_group_id        = each.value[1]
  source_security_group_id = each.value[0]
}

resource "aws_security_group_rule" "additional_slave_access_egress" {
  for_each = {
    for s in setproduct(local.emr_accessor_sg_ids, aws_security_group.additional_slave_sg.*.id) :
    "${s[0]}-${s[1]}" =>
    s
  }
  description              = "Additional slave external private egress"
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = -1
  security_group_id        = each.value[1]
  source_security_group_id = each.value[0]
}
