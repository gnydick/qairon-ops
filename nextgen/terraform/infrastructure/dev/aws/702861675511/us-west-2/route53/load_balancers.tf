data "aws_resourcegroupstaggingapi_resources" "vpn_load_balancer" {
  resource_type_filters = [
    "elasticloadbalancing:loadbalancer"]

  tag_filter {
    key = "Name"
    values = [
      "qairon-security-ovpn-default"]
  }
  tag_filter {
    key = "kubernetes.io/service-name"
    values = [
      "qairon-security/ovpn-default"]
  }

  tag_filter {
    key = "kubernetes.io/cluster/dev0"
    values = [
      "owned"]
  }
}

data "aws_lb" "vpn" {
  arn = data.aws_resourcegroupstaggingapi_resources.vpn_load_balancer.resource_tag_mapping_list[0].resource_arn
}
