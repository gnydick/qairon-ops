module "jobset-buckets" {
  for_each      = local.buckets
  source        = "../../modules/aws/s3_bucket_no_acl_no_logging_no_env"
  bucket_prefix = format("jobset-%s-%s-%s", var.jobset_name, each.key, var.account_id)
  sse_algorithm = "AES256"
  tags          = {}
}

resource "aws_s3_bucket_lifecycle_configuration" "expire-logs" {
  bucket = module.jobset-buckets["logs"].bucket_name

  rule {
    id = "cleanup-jobset-logs"
    expiration {
      days = 30
    }

    filter {
      prefix = "/"
    }
    status = "Enabled"
  }
}
