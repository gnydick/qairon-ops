output "accepter_vpc_id" {
  value = aws_vpc_peering_connection_accepter.peer.vpc_id
}

output "requester_vpc_id" {
  value = aws_vpc_peering_connection_accepter.peer.peer_vpc_id
}

output "atlas_cidr_block" {
  value = data.mongodbatlas_network_container.network_container_data.atlas_cidr_block
}

output "aws_acl_rule_ingress_id" {
  value = aws_network_acl_rule.allow_atlas_in_aws_acl_ingress.id
}

output "aws_acl_rule_egress_id" {
  value = aws_network_acl_rule.allow_atlas_in_aws_acl_egress.id
}