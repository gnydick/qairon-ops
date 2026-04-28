data "aws_iam_policy_document" "packer-instance-policy" {
  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:ListBucket"
    ]
    resources = [
      module.packer_instance_bucket.bucket_arn,
      "${module.packer_instance_bucket.bucket_arn}/*"
    ]
  }
}


