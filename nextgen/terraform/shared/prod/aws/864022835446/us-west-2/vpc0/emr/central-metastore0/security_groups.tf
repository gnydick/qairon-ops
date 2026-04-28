resource "aws_security_group" "additional_master_sg" {
  vpc_id = local.vpc_id
  tags   = {
    Name : "additional_master_sg"
  }
}
resource "aws_security_group" "additional_slave_sg" {
  vpc_id = local.vpc_id
  tags   = {
    Name : "additional_slave_sg"
  }
}


