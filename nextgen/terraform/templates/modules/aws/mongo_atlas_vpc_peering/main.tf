provider "mongodbatlas" {
  public_key  = var.atlas_public_key
  private_key = var.atlas_private_key
}

resource "mongodbatlas_network_container" "network_container" {
  project_id       = var.atlas_project_id
  atlas_cidr_block = var.atlas_cidr
  provider_name    = "AWS"
  region_name      = "US_WEST_2"
}

data "mongodbatlas_network_container" "network_container_data" {
  project_id          = var.atlas_project_id
  container_id        = mongodbatlas_network_container.network_container.container_id
}

resource "mongodbatlas_network_peering" "aws_atlas" {
  accepter_region_name   = var.aws_region
  project_id             = var.atlas_project_id
  container_id           = mongodbatlas_network_container.network_container.container_id
  provider_name          = "AWS"
  route_table_cidr_block = var.aws_vpc_cidr_block
  vpc_id                 = var.vpc_id
  aws_account_id         = var.aws_account_id
}

resource "aws_route" "peeraccess" {
  count                     = length(var.aws_route_tables_ids)
  route_table_id            = element(var.aws_route_tables_ids, count.index)
  destination_cidr_block    = var.atlas_cidr
  vpc_peering_connection_id = mongodbatlas_network_peering.aws_atlas.connection_id
  depends_on                = [aws_vpc_peering_connection_accepter.peer]
}

resource "mongodbatlas_project_ip_access_list" "aws_ips_access_list" {
  project_id = var.atlas_project_id
  cidr_block = var.aws_vpc_cidr_block
  comment    = "cidr block for AWS VPC"
}

resource "aws_vpc_peering_connection_accepter" "peer" {
  vpc_peering_connection_id = mongodbatlas_network_peering.aws_atlas.connection_id
  auto_accept = true
}

resource "aws_network_acl_rule" "allow_atlas_in_aws_acl_ingress" {
  network_acl_id = var.aws_network_acl_id
  rule_number    = 200
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = var.atlas_cidr
  from_port      = "27017"
  to_port        = "27019"
}

resource "aws_network_acl_rule" "allow_atlas_in_aws_acl_egress" {
  network_acl_id = var.aws_network_acl_id
  rule_number    = 200
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = var.atlas_cidr
  from_port      = "27017"
  to_port        = "27019"
}