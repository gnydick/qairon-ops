resource "aws_security_group" "helix-sg" {
  name_prefix = "helix-sg-"
  vpc_id = var.vpc_id
}

resource "aws_security_group_rule" "helix-ssh-from-access-ingress" {
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  security_group_id = aws_security_group.helix-sg.id
  type              = "ingress"
  cidr_blocks       = var.ssh_access_cidrs
}

resource "aws_security_group_rule" "helix-p4-from-vpc-ingress" {
  from_port         = 1666
  to_port           = 1666
  protocol          = "tcp"
  security_group_id = aws_security_group.helix-sg.id
  type              = "ingress"
  cidr_blocks       = [var.vpc_cidr]
}

resource "aws_security_group_rule" "helix-p4-from-access-ingress" {
  from_port         = 1666
  to_port           = 1666
  protocol          = "tcp"
  security_group_id = aws_security_group.helix-sg.id
  type              = "ingress"
  cidr_blocks       = var.access_cidrs
}


# will be used if we use the broker
#resource "aws_security_group_rule" "helix-p4-1999-from-vpc-ingress" {
#  from_port         = 1999
#  to_port           = 1999
#  protocol          = "tcp"
#  security_group_id = aws_security_group.helix-sg.id
#  type              = "ingress"
#  cidr_blocks       = [var.vpc_cidr]
#}
#
#resource "aws_security_group_rule" "helix-p4-1999-from-access-ingress" {
#  from_port         = 1999
#  to_port           = 1999
#  protocol          = "tcp"
#  security_group_id = aws_security_group.helix-sg.id
#  type              = "ingress"
#  cidr_blocks       = var.access_cidrs
#}


resource "aws_security_group_rule" "helix-to-everywhere-egress" {
  from_port         = 0
  to_port           = 0
  protocol          = -1
  security_group_id = aws_security_group.helix-sg.id
  type              = "egress"
  cidr_blocks = ["0.0.0.0/0"]
}
