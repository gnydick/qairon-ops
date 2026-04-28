module "bucket" {
  source = "./bucket_def"
  bucket_prefix = format("%s", var.bucket_prefix)
}

module "logging_bucket" {
  source = "./bucket_def"
  bucket_prefix = format("logging-%s", var.bucket_prefix)
}


resource "aws_s3_bucket_acl" "log_bucket_acl" {
  bucket = module.logging_bucket.bucket_id
  acl    = "log-delivery-write"
}


resource "aws_s3_bucket_logging" "logging_config" {
  bucket        = module.bucket.bucket_id
  target_bucket = module.logging_bucket.bucket_id
  target_prefix = "/log"

}





