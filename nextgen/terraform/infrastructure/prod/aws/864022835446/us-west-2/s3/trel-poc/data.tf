locals {
  trel-role-arn = "arn:aws:iam::845786616827:user/ganil"
}

data "aws_iam_role" "emr-from-ec2" {
  name = "TestRoleForFCreateEMRFromEC2"
}

data "aws_iam_policy_document" "bucket-policy-doc" {
  statement {
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = [module.bucket.bucket_arn, "${module.bucket.bucket_arn}/*"]
    principals {
      identifiers = [
        local.trel-role-arn
      ]
      type = "AWS"
    }
  }

  statement {
    actions   = ["s3:GetObject", "s3:ListBucket", "s3:PutObject"]
    resources = [module.bucket.bucket_arn, "${module.bucket.bucket_arn}/*"]
    principals {
      identifiers = [
        data.aws_iam_role.emr-from-ec2.arn
      ]
      type = "AWS"
    }
  }
}
