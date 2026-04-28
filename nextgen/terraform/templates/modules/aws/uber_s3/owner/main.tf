/*
s3_bucket_v3: uses new terraform resources for configuring buckets, instead of deprecated parameters.
*/
locals {
  bucket         = "${var.bucket_prefix}.s3-bucket"
  logging_bucket = "${var.bucket_prefix}-logging.s3-bucket"
}


resource "aws_s3_bucket_versioning" "bucket-versioning" {
  bucket = aws_s3_bucket.bucket.bucket
  versioning_configuration {
    status = "Enabled"
  }
}

### Main bucket ###
resource "aws_s3_bucket" "bucket" {
  bucket_prefix = local.bucket
  tags          = merge(
    var.tags,
    {
      "Name" = local.bucket
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "bucket" {
  bucket = aws_s3_bucket.bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
      kms_master_key_id = var.kms_arn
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

resource "aws_s3_bucket_policy" "policy" {
  bucket = aws_s3_bucket.bucket.bucket
  policy = data.aws_iam_policy_document.policy.json
}

resource "aws_s3_bucket_policy" "logging-policy" {
  bucket = aws_s3_bucket.logging.bucket
  policy = data.aws_iam_policy_document.logging-policy.json
}


data "aws_iam_policy_document" "policy" {

  statement {
    actions = [
      "s3:*"
    ]
    effect    = "Allow"
    resources = [
      aws_s3_bucket.bucket.arn,
      "${aws_s3_bucket.bucket.arn}/*"
    ]
    principals {
      type        = "AWS"
      identifiers = [var.bucket_owner_role]
    }
  }
}
data "aws_iam_policy_document" "logging-policy" {


  statement {
    actions = [
      "s3:PutObject"
    ]
    effect    = "Allow"
    resources = [
      "${aws_s3_bucket.logging.arn}/*"
    ]
    principals {
      type        = "Service"
      identifiers = ["logging.s3.amazonaws.com"]
    }
  }
}

resource "aws_s3_bucket_ownership_controls" "bucket" {
  bucket = aws_s3_bucket.bucket.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}


resource "aws_s3_bucket_logging" "bucket" {
  bucket        = aws_s3_bucket.bucket.id
  target_bucket = aws_s3_bucket.logging.id
  target_prefix = "log/"
}
###

resource "aws_s3_bucket_lifecycle_configuration" "logging-lifecycle" {
  bucket = aws_s3_bucket.logging.bucket

  rule {
    id     = "default-logging-rule"
    status = "Enabled"

    expiration {
      days = 15
    }

    filter {
      prefix = "logs/"
    }
  }
}


### Logging bucket ###
resource "aws_s3_bucket" "logging" {
  bucket_prefix = local.logging_bucket
  force_destroy = true
  tags = merge(
    var.tags,
    {
      "Name" = local.logging_bucket
    }
  )
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logging" {
  bucket = aws_s3_bucket.logging.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = var.sse_algorithm
    }
  }
}

resource "aws_s3_bucket_public_access_block" "logging" {
  bucket = aws_s3_bucket.logging.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

}

resource "aws_s3_bucket_ownership_controls" "logging" {
  bucket = aws_s3_bucket.logging.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}


