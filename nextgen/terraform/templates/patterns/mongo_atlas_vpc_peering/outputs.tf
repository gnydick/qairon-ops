output "accepter_vpc_id" {
  value = module.mongo_atlas_vpc_peering.accepter_vpc_id
}

output "requester_vpc_id" {
  value = module.mongo_atlas_vpc_peering.requester_vpc_id
}

output "atlas_cidr_block" {
  value = module.mongo_atlas_vpc_peering.atlas_cidr_block
}

output "aws_acl_rule_ingress_id" {
  value = module.mongo_atlas_vpc_peering.aws_acl_rule_ingress_id
}

output "aws_acl_rule_egress_id" {
  value = module.mongo_atlas_vpc_peering.aws_acl_rule_egress_id
}