module "mongo_atlas_vpc_peering" {
  source = "../../modules/aws/mongo_atlas_vpc_peering"
  atlas_public_key = var.atlas_public_key
  atlas_private_key = var.atlas_private_key
  atlas_project_id = var.atlas_project_id
  aws_account_id = var.aws_account_id
  aws_region = var.aws_region
  aws_vpc_cidr_block = var.aws_vpc_cidr_block
  vpc_id = var.vpc_id
  atlas_region = var.atlas_region
  provider_name = "AWS"
  atlas_network_container_id = var.atlas_network_container_id
  atlas_cidr = var.atlas_cidr
  aws_network_acl_id = var.aws_network_acl_id
  aws_route_tables_ids = var.aws_route_tables_ids
}