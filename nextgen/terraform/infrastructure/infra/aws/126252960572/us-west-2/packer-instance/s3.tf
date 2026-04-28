module "packer_instance_bucket" {
  source = "../../../../../../templates/modules/aws/s3_versioned"
  bucket_prefix = "packer-instance"
  s3_acl = "private"
  tags = {}
}

resource "aws_s3_bucket_policy" "windows_builder_binaries_policy" {
  bucket = module.packer_instance_bucket.bucket_name
  policy = data.aws_iam_policy_document.bucket_policy.json
}

data "aws_iam_policy_document" "bucket_policy" {
  statement {
    actions = [
      "s3:GetObject",
      "s3:ListBucket"
    ]
    effect = "Allow"
    principals {
      identifiers = [module.packer.role_arn]
      type = "AWS"
    }
    resources = [
      module.packer_instance_bucket.bucket_arn,
      "${module.packer_instance_bucket.bucket_arn}/*"
    ]
  }
}

