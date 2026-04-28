resource "aws_s3_bucket" "bucket" {
  bucket_prefix = var.bucket_prefix

  tags = merge(
    var.tags,
    {
      "Prefix" = var.bucket_prefix
    }
  )
}

resource "aws_s3_bucket_ownership_controls" "bucket" {
  bucket = aws_s3_bucket.bucket.bucket
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "bucket" {
  bucket = aws_s3_bucket.bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


resource "aws_s3_bucket_acl" "bucket" {
  depends_on = [aws_s3_bucket_ownership_controls.bucket]
  bucket = aws_s3_bucket.bucket.bucket
  acl    = "private"
}


resource "aws_s3_bucket" "logging" {
  bucket_prefix = format("%s-logging", var.bucket_prefix)

  tags = merge(
    var.tags,
    {
      "Prefix" = format("%s-logging", var.bucket_prefix)
    }
  )
}




resource "aws_s3_bucket_public_access_block" "logging" {
  bucket = aws_s3_bucket.logging.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


resource "aws_s3_bucket_acl" "logging" {
  depends_on = [aws_s3_bucket_ownership_controls.logging]
  bucket = aws_s3_bucket.logging.bucket
  acl    = "log-delivery-write"
}


resource "aws_s3_bucket_logging" "logging" {
  bucket        = aws_s3_bucket.bucket.bucket
  target_bucket = aws_s3_bucket.logging.bucket
  target_prefix = "log/"
}

resource "aws_s3_bucket_ownership_controls" "logging" {
  bucket = aws_s3_bucket.logging.bucket
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}
