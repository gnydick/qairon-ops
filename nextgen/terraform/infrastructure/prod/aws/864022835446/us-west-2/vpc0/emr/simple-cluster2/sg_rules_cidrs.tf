# this implementation round-robins each group of subnets to a different security group since there is a
# limit of 4 additional primary and secondary groups each. there is a limit to the number of rules per group also
# so we distribute the subnets across the groups

resource "aws_security_group_rule" "additional_primary_cidrs_ingress" {
  count = length(local.prim_add_sg_ids)
  from_port = 0
  protocol = "-1"
  security_group_id = element(local.prim_add_sg_ids, count.index)
  to_port = 0
  type = "ingress"
  cidr_blocks = tolist(element(local.referenced_primary_additional_subnets, count.index))
}

resource "aws_security_group_rule" "additional_secondary_cidrs_ingress" {
  count = length(local.second_add_sg_ids)
  from_port = 0
  protocol = "-1"
  security_group_id = element(local.second_add_sg_ids, count.index)
  to_port = 0
  type = "ingress"
  cidr_blocks = tolist(element(local.referenced_secondary_additional_subnets, count.index))
}

resource "aws_security_group_rule" "additional_primary_cidrs_egress" {
  count = length(local.prim_add_sg_ids)
  from_port = 0
  protocol = "-1"
  security_group_id = element(local.prim_add_sg_ids, count.index)
  to_port = 0
  type = "egress"
  cidr_blocks = tolist(element(local.referenced_primary_additional_subnets, count.index))
}

resource "aws_security_group_rule" "additional_secondary_cidrs_egress" {
  count = length(local.second_add_sg_ids)
  from_port = 0
  protocol = "-1"
  security_group_id = element(local.second_add_sg_ids, count.index)
  to_port = 0
  type = "egress"
  cidr_blocks = tolist(element(local.referenced_secondary_additional_subnets, count.index))
}
