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
      "arn:aws:s3:::${var.remote-statev2-shared.s3_log_bucket_domain_name}/${var.shared_key}/",
      "arn:aws:s3:::${var.remote-statev2-shared.s3_runtime_bucket_name}/${var.shared_key}/*",
      "arn:aws:s3:::${var.remote-statev2-shared.s3_log_bucket_name}/${var.shared_key}/",
      "arn:aws:s3:::${var.remote-statev2-shared.s3_log_bucket_name}/${var.shared_key}/*",
      "arn:aws:s3:::${var.remote-statev2-shared.s3_data_bucket_name}/${var.shared_key}/",
      "arn:aws:s3:::${var.remote-statev2-shared.s3_data_bucket_name}/${var.shared_key}/*",
    ]

  }
}
