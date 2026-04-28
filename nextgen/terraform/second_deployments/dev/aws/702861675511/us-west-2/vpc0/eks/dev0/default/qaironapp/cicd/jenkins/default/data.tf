data "aws_resourcegroupstaggingapi_resources" "jenkins-nlb" {
  resource_type_filters = [
    "elasticloadbalancing:loadbalancer"]

  tag_filter {
    key = "Name"
    values = [
      "jenkins-default-alb"]
  }
}
