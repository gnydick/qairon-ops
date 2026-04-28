data "aws_route53_zone" "public-infra-qairon-zone" {
  name = "infra.qairon.com"
  private_zone = false
}


data "aws_resourcegroupstaggingapi_resources" "qairon-nlb" {
  resource_type_filters = [
    "elasticloadbalancing:loadbalancer"]

  tag_filter {
    key = "Name"
    values = [
      "qairon-default-nlb"]
  }
}

data "aws_lb" "qairon-nlb" {
  arn = data.aws_resourcegroupstaggingapi_resources.qairon-nlb.resource_tag_mapping_list[0].resource_arn
}
