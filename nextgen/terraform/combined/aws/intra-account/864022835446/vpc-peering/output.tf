output "old-cidr" {
  value = data.aws_vpc.de-old-vpc.cidr_block
}

output "routes" {

  value = tomap({
    for k, route in aws_route.vpc_peering_routes : k => route
  })

}
