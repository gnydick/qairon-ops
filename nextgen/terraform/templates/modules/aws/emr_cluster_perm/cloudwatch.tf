resource "aws_cloudwatch_log_group" "cluster-log-group" {
  name = format("%s/%s", var.shared_key, aws_emr_cluster.default.name)
  tags = var.tags
}

