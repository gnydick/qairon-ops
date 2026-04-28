module "logs_bucket" {
  source        = "../../../../../../../../templates/modules/aws/s3_bucket_single"
#  source        = "../../../../../../../../templates/modules/aws/uber_s3"
  bucket_prefix = format("%s-spark-streaming-job-logs", data.aws_caller_identity.core-lib.id)
  s3_acl        = "private"
  sse_algorithm = "AES256"
  tags          = {}
  bucket_owner_role = ""


}


