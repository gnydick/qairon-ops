#output "endpoint_subnets" {
#  value = aws_lb.qairon-nlb.subnets
#}
#
#data "aws_subnet" "endpoint_subnets" {
#  for_each = toset(aws_lb.qairon-nlb.subnets)
#  id       = each.value
#}
#
#output "endpoint_subnet_cidr_blocks" {
#  value = [for s in data.aws_subnet.endpoint_subnets : s.cidr_block]
#}