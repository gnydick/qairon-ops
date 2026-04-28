data "aws_iam_role" "powerusers" {
  name = "AWSReservedSSO_AWSPowerUserAccess_e5257b73f222a5e2"
}
data "aws_iam_role" "administrators" {
  name = "AWSReservedSSO_AWSAdministratorAccess_10a4b72f30512591"
}


data "aws_iam_policy_document" "exec-role-access" {
  statement {
    actions   = ["s3:GetObject", "s3:ListBucket", "s3:PutObject"]
    resources = [module.source_bucket.bucket_arn, "${module.source_bucket.bucket_arn}/*"]
    principals {
      identifiers = [
        aws_iam_role.mwaa-execution.arn
      ]
      type = "AWS"
    }
  }
}
data "aws_iam_policy_document" "reader-bucket-policy-doc" {
  statement {
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = [module.source_bucket.bucket_arn, "${module.source_bucket.bucket_arn}/*"]
    principals {
      identifiers = [
        data.aws_iam_role.powerusers.arn,
        data.aws_iam_role.administrators.arn
      ]
      type = "AWS"
    }
  }
}

data "aws_iam_policy_document" "mwaa-bucket-access-policy-document" {
  source_policy_documents = concat(
    [
      data.aws_iam_policy_document.exec-role-access.json,
      data.aws_iam_policy_document.reader-bucket-policy-doc.json
    ])
}

#resource "aws_s3_bucket_policy" "mwaa-bucket-access-policy" {
#
#  bucket = module.source_bucket.bucket_name
#  policy = data.aws_iam_policy_document.mwaa-bucket-access-policy-document.json
#}


data "aws_iam_policy_document" "sa-assume-role-policy" {
  statement {
    actions = ["sts:AssumeRole"]
    effect  = "Allow"

    principals {
      type        = "Service"
      identifiers = ["airflow.amazonaws.com", "airflow-env.amazonaws.com"]
    }
  }
}



data "aws_iam_policy_document" "warehouse" {
  statement {
    effect  = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject"
    ]
    resources = [
      var.shared_warehouse_bucket_arn,
      format("%s/*", var.shared_warehouse_bucket_arn)
    ]
  }
}
