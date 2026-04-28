resource "aws_security_group" "qairon-out" {
  vpc_id = local.vpc_id
  name = "qairon-access-out"
}

resource "aws_security_group_rule" "qairon-out-rule" {
  cidr_blocks = ["0.0.0.0/0"]
  from_port = 5001
  protocol = "tcp"
  security_group_id = aws_security_group.qairon-out.id
  to_port = 5001
  type = "egress"
}
