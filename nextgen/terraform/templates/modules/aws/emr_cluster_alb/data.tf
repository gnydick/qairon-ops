data "aws_partition" "current" {}
data "aws_caller_identity" "core-lib" {}

data "aws_instance" "master" {

  filter {
    name   = "tag:aws:elasticmapreduce:instance-group-role"
    values = ["MASTER"]
  }

  filter {
    name   = "tag:aws:elasticmapreduce:job-flow-id"
    values = [var.cluster_id]
  }
}
