data "aws_route53_zone" "public-dev-qairon-zone" {
  name = "dev.qairon.com"
  private_zone = false
}


data "aws_resourcegroupstaggingapi_resources" "ovpn-nlb" {
  resource_type_filters = [
    "elasticloadbalancing:loadbalancer"]

  tag_filter {
    key = "Name"
    values = [
      "qairon-security-ovpn-default"]
  }
}

data "aws_lb" "ovpn-nlb" {
  arn = data.aws_resourcegroupstaggingapi_resources.ovpn-nlb.resource_tag_mapping_list[0].resource_arn
}
