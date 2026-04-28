data "aws_resourcegroupstaggingapi_resources" "jenkins-alb" {
  resource_type_filters = [
    "elasticloadbalancing:loadbalancer"]

  tag_filter {
    key = "Name"
    values = [
      "jenkins-alb"]
  }
}
