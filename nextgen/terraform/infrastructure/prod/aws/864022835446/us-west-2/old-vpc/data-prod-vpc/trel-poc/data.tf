locals {
  vpc_id = "vpc-0c624991787d97130"
  cluster_id = "j-1M5PIO8VYY4I0"
}
data "aws_security_group" "presto_prod_emr_service_sg" {
  name   = "production-emr"
  vpc_id = local.vpc_id
  filter {
    name   = "tag:Name"
    values = ["production.data-prod.production-emr.sg"]
  }
}

data "aws_security_group" "sg_named_default" {
  name   = "default"
  vpc_id = local.vpc_id
}

data "aws_subnet" "emr_subnet_a" {
  availability_zone = "us-west-2a"
  vpc_id = local.vpc_id
  filter {
    name   = "tag:Name"
    values = ["production-emr-presto-us-west-2a"]
  }
}
data "aws_subnet" "emr_subnet_b" {
  availability_zone = "us-west-2b"
  vpc_id = local.vpc_id
  filter {
    name   = "tag:Name"
    values = ["production.data-prod.emr.private.us-west-2b"]
  }
}

data "aws_resourcegroupstaggingapi_resources" "emr_cluster_hint" {
  resource_type_filters = [
    "elasticmapreduce:cluster"
  ]

  tag_filter {
    key    = "related:to"
    values = [
      "trino"
    ]
  }
}

data "aws_route53_zone" "public_zone" {
  name = "data.imvu.com"
}

data "aws_instance" "master" {


  filter {
    name   = "tag:aws:elasticmapreduce:instance-group-role"
    values = ["MASTER"]
  }

  filter {
    name   = "tag:aws:elasticmapreduce:job-flow-id"
    values = [local.cluster_id]
  }
}

locals {
  whitelist = toset(["54.80.61.20/32", "76.126.164.226/32"])
}
