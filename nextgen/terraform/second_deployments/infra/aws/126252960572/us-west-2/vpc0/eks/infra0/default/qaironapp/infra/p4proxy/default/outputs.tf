output "endpoint_subnets" {
  value = data.aws_lb.p4proxy-nlb.subnets
}

data "aws_subnet" "endpoint_subnets" {
  for_each = toset(data.aws_lb.p4proxy-nlb.subnets)
  id       = each.value
}

output "endpoint_subnet_cidr_blocks" {
  value = [for s in data.aws_subnet.endpoint_subnets : s.cidr_block]
}
