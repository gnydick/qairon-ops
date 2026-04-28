resource "aws_security_group" "swarm-sg" {
  name_prefix = "swarm-sg-"
  vpc_id = var.vpc_id
}


resource "aws_security_group_rule" "swarm-ssh-from-access-ingress" {
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  security_group_id = aws_security_group.swarm-sg.id
  type              = "ingress"
  cidr_blocks       = var.ssh_access_cidrs
}

resource "aws_security_group_rule" "swarm-http-from-vpc-ingress" {
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  security_group_id = aws_security_group.swarm-sg.id
  type              = "ingress"
  cidr_blocks       = [var.vpc_cidr]
}

resource "aws_security_group_rule" "swarm-p4-from-vpc-ingress" {
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  security_group_id = aws_security_group.swarm-sg.id
  type              = "ingress"
  cidr_blocks       = [var.vpc_cidr]
}

resource "aws_security_group_rule" "swarm-p4-from-access-ingress" {
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  security_group_id = aws_security_group.swarm-sg.id
  type              = "ingress"
  cidr_blocks       = var.access_cidrs
}


resource "aws_security_group_rule" "swarm-to-everywhere-egress" {
  from_port         = 0
  to_port           = 0
  protocol          = -1
  security_group_id = aws_security_group.swarm-sg.id
  type              = "egress"
  cidr_blocks       = ["0.0.0.0/0"]
}

