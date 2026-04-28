resource "aws_s3_bucket_public_access_block" "bucket" {
  bucket = aws_s3_bucket.bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

}

resource "aws_s3_bucket" "logging" {
  bucket_prefix = format("%s-logging", var.bucket_prefix)
  acl = "log-delivery-write"


tags = merge(
  var.tags,
  {
    "Prefix" = format("%s-logging", var.bucket_prefix)
  }
  )
}


resource "aws_s3_bucket" "bucket" {
  bucket_prefix = var.bucket_prefix
  acl    = var.s3_acl
 versioning {
   enabled = true
 }
  logging {
    target_bucket = aws_s3_bucket.logging.id
    target_prefix = "log/"
  }


  tags = merge(
    var.tags,
    {
      "Prefix" = var.bucket_prefix
    }
  )
}

