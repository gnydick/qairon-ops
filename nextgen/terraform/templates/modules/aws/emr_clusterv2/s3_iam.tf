data "aws_iam_policy_document" "s3_emr_policy_doc" {
  statement {
    actions = [
      "s3:GetObject",
      "s3:GetObjectAcl",
      "s3:GetObjectAttributes",
      "s3:PutObject",
      "s3:ListBucket"
    ]
    effect    = "Allow"
    resources = [
      "arn:aws:s3:::${var.runtime_bucket_name}/${var.shared_key}/",
      "arn:aws:s3:::${var.runtime_bucket_name}/${var.shared_key}/*",
      "arn:aws:s3:::${var.logging_bucket_name}/${var.shared_key}/",
      "arn:aws:s3:::${var.logging_bucket_name}/${var.shared_key}/*",
      "arn:aws:s3:::${var.data_bucket_name}/${var.shared_key}/",
      "arn:aws:s3:::${var.data_bucket_name}/${var.shared_key}/*",
    ]

  }
}
