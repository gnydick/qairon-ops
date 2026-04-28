data "aws_vpc" "de-old-vpc" {
  id = var.old_vpc_id
}

resource "aws_vpc_peering_connection" "gen2-to-old" {
  peer_vpc_id = var.old_vpc_id
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  auto_accept = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  requester {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    "Name": "Gen2_to_DE_old"
  }
}

resource "aws_route" "vpc_peering_routes" {
  for_each                  = {for k, v in data.terraform_remote_state.vpc.outputs.private_route_table_ids["vpc0"] : k=>v}
  route_table_id            = each.value
  destination_cidr_block    = data.aws_vpc.de-old-vpc.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.gen2-to-old.id
}