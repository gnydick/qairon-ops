data "aws_resourcegroupstaggingapi_resources" "qairon-alb-targets" {
  resource_type_filters = [
    "elasticloadbalancing:loadbalancer"]

  tag_filter {
    key = "Name"
    values = [
      "qairon-default-alb"]
  }
}
