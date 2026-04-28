module "helm-bucket" {
  source = "../../../../../../../../../../../../../templates/modules/aws/s3_bucket"
  s3_acl = "private"
  bucket_prefix = "helm-repo-126252960572"
  tags = local.global_tags
}


resource "aws_s3_bucket_object" "helm-stable" {
  bucket = module.helm-bucket.bucket_name
  key = "stable/"
  source = "/dev/null"
  acl = "private"
}

resource "aws_s3_bucket_policy" "xaccount-repo-access" {

  bucket = module.helm-bucket.bucket_name
  policy = data.aws_iam_policy_document.xaccount-ro-policy-doc.json
}


data "aws_iam_policy_document" "xaccount-ro-policy-doc" {
  statement {
    actions = ["s3:GetObject","s3:ListBucket"]
    resources = [module.helm-bucket.bucket_arn, "${module.helm-bucket.bucket_arn}/*"]
    principals {
      identifiers = var.ro_principal_identifiers
      type = "AWS"
    }
  }
}