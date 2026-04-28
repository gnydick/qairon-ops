# This module enabled VPC flow logs for old VPC
# This is temporary solution

data "aws_vpc" "old_vpc"{
  id = var.vpc_id
}


module "vpc_flow_logs_bucket" {
  source        = "../../../../../../../templates/modules/aws/s3_bucket_single"
  bucket_prefix = format("%s-%s-vpc-flow-logs", data.aws_caller_identity.core-lib.id, data.aws_vpc.old_vpc.id)
  s3_acl        = "private"
  sse_algorithm = "AES256"
  tags          = {}
}

resource "aws_s3_bucket_lifecycle_configuration" "vpc_flow_logs_lifecycle" {
  bucket = module.vpc_flow_logs_bucket.bucket_name

  rule {
    id = "vpc-flow-logs expiration"
    filter {}

    expiration {
      days = 90
    }

    status = "Enabled"
  }
}


resource "aws_flow_log" "old_vpc" {
  log_destination      = module.vpc_flow_logs_bucket.bucket_arn
  log_destination_type = "s3"
  traffic_type         = "ALL"
  vpc_id               = data.aws_vpc.old_vpc.id
}


