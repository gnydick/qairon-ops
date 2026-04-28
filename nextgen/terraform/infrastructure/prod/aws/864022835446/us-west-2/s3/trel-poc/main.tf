module "bucket" {
  source        = "../../../../../../../templates/modules/aws/s3_bucket_no_acl"
  bucket_prefix = format("%s-trel-poc", var.account_id)
  sse_algorithm = "AES256"
  tags          = {}
}

resource "aws_s3_bucket_policy" "bucket-policy" {
  bucket = module.bucket.bucket_name
  policy = data.aws_iam_policy_document.bucket-policy-doc.json
}






