/*
s3_bucket_v3: uses new terraform resources for configuring buckets, instead of deprecated parameters.
*/

locals {
  bucket         = format("%s-%s.s3-bucket",var.environment, var.bucket_prefix)
}


### Main bucket ###
resource "aws_s3_bucket" "bucket" {
  bucket = local.bucket

  tags = merge(
    var.tags,
    {
      "Name" = local.bucket
    }
  )
}

resource "aws_s3_bucket_server_side_encryption_configuration" "bucket" {
  bucket = aws_s3_bucket.bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = var.sse_algorithm
    }
  }
}

resource "aws_s3_bucket_public_access_block" "bucket" {
  bucket = aws_s3_bucket.bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

}




resource "aws_s3_bucket_ownership_controls" "bucket" {
  bucket = aws_s3_bucket.bucket.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}


