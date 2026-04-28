output "vpc_ids" {
  value = tomap({
  for k, vpc_id in module.vpcs : k => vpc_id.vpc_id
  })
}


output "private_subnet_ids" {
  value = tomap({
  for k, vpc in module.vpcs : k => vpc.private_subnet_ids
  })
}

output "public_subnet_ids" {
  value = tomap({
  for k, vpc in module.vpcs : k => vpc.public_subnet_ids
  })
}

output "private_route_table_ids" {
  value = tomap({
  for k, vpc in module.vpcs : k => vpc.private_route_table_ids
  })
}

output "public_route_table_ids" {
  value = tomap({
  for k, vpc in module.vpcs : k => vpc.public_route_table_ids
  })
}


output "vpc_cidr" {
  value = tomap({
  for k, vpc in module.vpcs : k => vpc.vpc_cidr_block
  })
}


output "network_acl_id" {
  value = tomap({
  for k, vpc in module.vpcs : k => vpc.network_acl_id
  })
}

output "secrets" {
  value = tomap({
  for k, vpc in module.vpcs : k => vpc.secrets
  })
}