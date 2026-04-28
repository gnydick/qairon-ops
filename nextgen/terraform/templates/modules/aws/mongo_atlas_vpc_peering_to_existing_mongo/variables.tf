variable "atlas_public_key" {
  description = "The public API key for MongoDB Atlas"
}
variable "atlas_private_key" {
  description = "The private API key for MongoDB Atlas"
}
variable "atlas_region" {
  description = "Atlas Region"
}
variable "atlas_network_container_id" {
  description = "Cloud provider name"
}
variable "aws_region" {
  description = "AWS Region"
}
variable "aws_account_id" {
  description = "My AWS Account ID"
}
variable "atlas_project_id" {
  description = "Atlas Project ID"
}

variable "aws_vpc_cidr_block" {
  description = "AWS VPC cidr block"
}
variable "vpc_id" {
  description = "ID of the AWS VPC"
}

variable "provider_name" {
  description = "Cloud provider name"
}

variable "aws_route_tables_ids" {
  description = "ID's of the AWS VPC RouteTables"
#  type        = map(list(string))
}

variable "container_id" {}

variable "aws_network_acl_id" {}

variable "atlas_cidr" {}
