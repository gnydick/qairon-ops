module "archive_bucket" {
  source        = "../../../../../../templates/modules/aws/s3_bucket_kms_encrypted"
  s3_acl        = "private"
  bucket_prefix = "qairon-archive-bucket"
  tags          = local.global_tags
  kms_arn       = aws_kms_key.archive_key.arn
}


resource "aws_kms_key" "archive_key" {
  description              = "key to enc/dec qairon archive files"
  enable_key_rotation      = true
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  policy = data.aws_iam_policy_document.kms_policy.json
}


data "aws_iam_policy_document" "kms_policy" {
  statement {
    sid = "Allow KMS Use"
    effect = "Allow"
    actions = [
      "kms:*"
    ]
    resources = ["*"]
    principals {
      identifiers = [aws_iam_role.archive_bucket_role.arn,"arn:aws:iam::126252960572:root"]
      type        = "AWS"
    }
  }
}


resource "aws_kms_alias" "archive_key_alias" {
  target_key_id = aws_kms_key.archive_key.id
  name = "alias/archive-qairon-key"
}

resource "aws_s3_bucket_lifecycle_configuration" "archive_lifecycle" {
  bucket = module.archive_bucket.bucket_name

  rule {
    id = "cloudwatch expiration"
    filter {
      prefix = "cloudwatch/"
    }

    expiration {
      days = 90
    }

    status = "Enabled"
  }
  rule {
    id = "ecr transitioning"
    filter {
      prefix = "ecr/"
    }

    transition {
      storage_class = "DEEP_ARCHIVE"
      days = 1
    }

    status = "Enabled"
  }
  rule {
    id = "mongo-snapshots transitioning"
    filter {
      prefix = "mongo-snapshots/"
    }

    transition {
      storage_class = "DEEP_ARCHIVE"
      days = 1
    }

    status = "Enabled"
  }
  rule {
    id = "s3 transitioning"
    filter {
      prefix = "s3/"
    }

    transition {
      storage_class = "DEEP_ARCHIVE"
      days = 1
    }

    status = "Enabled"
  }
  rule {
    id = "secrets transitioning"
    filter {
      prefix = "secrets"
    }

    transition {
      storage_class = "DEEP_ARCHIVE"
      days = 1
    }

    status = "Enabled"
  }
}


