data "aws_iam_policy_document" "job-role-assume-policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }
    effect = "Allow"
  }

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = flatten([var.additional_role_arns, var.proxy_role_arn])
    }
  }

}

data "aws_iam_policy_document" "job_role_policy_doc" {
  statement {
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = [
      "arn:aws:s3:::aws-glue-jes-prod-us-west-2-assets",
      "arn:aws:s3:::aws-glue-jes-prod-us-west-2-assets/*"
    ]
    effect = "Allow"
  }




  statement {
    actions = [
      "s3:*"

    ]

    resources = [
      "${var.jobset_bucket_arns["scripts"]}/${var.job_name}",
      "${var.jobset_bucket_arns["scripts"]}/${var.job_name}/*",
      "${var.jobset_bucket_arns["logs"]}/${var.job_name}",
      "${var.jobset_bucket_arns["logs"]}/${var.job_name}/*",
      "${var.jobset_bucket_arns["data"]}/${var.job_name}",
      "${var.jobset_bucket_arns["data"]}/${var.job_name}/*"
    ]
    effect = "Allow"
  }
  statement {
    actions = [
      "s3:GetObject",
      "s3:ListBucket",
      "s3:Get*",
      "s3:PutObject"
    ]

    resources = [
      "${var.jobset_bucket_arns["data"]}",
      "${var.jobset_bucket_arns["data"]}/*"
    ]
    effect = "Allow"
  }
  statement {
    actions = ["iam:PassRole"]
    effect = "Allow"

    resources = [aws_iam_role.job_role.arn]
    condition {
      test     = "StringLike"
      variable = "iam:PassedToService"
      values   = [
        "glue.amazonaws.com"
      ]
    }
  }
  statement {
    actions = [
      "cloudwatch:PutMetricData",
      "cloudwatch:GetMetricData",
      "cloudwatch:ListMetrics"
    ]
    resources = ["*"]
    effect    = "Allow"
  }

  statement {
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    effect = "Allow"

    resources = [format("arn:aws:logs:%s:%s:log-group:*:*", var.region, var.account_id)]
  }
  ### glue job specific resources...
  statement {
    actions = [
      "glue:CreateSession",
      "glue:GetClassifier*",
      "glue:GetJobRun*"
    ]
    effect = "Allow"

    resources = [
      "arn:aws:glue:${var.region}:${var.account_id}:catalog",
      "arn:aws:glue:${var.region}:${var.account_id}:database/default",
      "arn:aws:glue:${var.region}:${var.account_id}:table/default/e*1*",
      "arn:aws:glue:${var.region}:${var.account_id}:connection/connection2",
      "arn:aws:glue:${var.region}:${var.account_id}:session/*"

    ]
  }
}

data "aws_iam_policy_document" "proxy-role-policy" {

  statement {
    actions = [
      "glue:CreateSession",
      "glue:GetClassifier*",
      "glue:Get*",
      "glue:RunStatement"
    ]
    effect = "Allow"

    resources = [
      "arn:aws:glue:${var.region}:${var.account_id}:catalog",
      "arn:aws:glue:${var.region}:${var.account_id}:database/default",
      "arn:aws:glue:${var.region}:${var.account_id}:table/default/e*1*",
      "arn:aws:glue:${var.region}:${var.account_id}:connection/connection2",
      "arn:aws:glue:${var.region}:${var.account_id}:session/*"

    ]
  }

  statement {
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = [
      "arn:aws:s3:::aws-glue-jes-prod-us-west-2-assets",
      "arn:aws:s3:::aws-glue-jes-prod-us-west-2-assets/*"
    ]
    effect = "Allow"
  }
  statement {
    actions = [
      "s3:DeleteObject",
      "s3:GetObject",
      "s3:ListBucket",
      "s3:PutObject"
    ]

    resources = [
      "${var.jobset_bucket_arns["scripts"]}/${var.job_name}",
      "${var.jobset_bucket_arns["scripts"]}/${var.job_name}/*",
      "${var.jobset_bucket_arns["logs"]}/${var.job_name}",
      "${var.jobset_bucket_arns["logs"]}/${var.job_name}/*",
      "${var.jobset_bucket_arns["data"]}/${var.job_name}",
      "${var.jobset_bucket_arns["data"]}/${var.job_name}/*"
    ]
    effect = "Allow"
  }
  statement {
    actions = [
      "s3:*"
    ]

    resources = [
      "${var.jobset_bucket_arns["data"]}",
      "${var.jobset_bucket_arns["data"]}/*"
    ]
    effect = "Allow"
  }
  statement {
    actions = [
      "s3:List*",
    ]

    resources = [
      var.jobset_bucket_arns["data"],
      "${var.jobset_bucket_arns["data"]}/*"
    ]
    effect = "Allow"
  }
  statement {
    actions = [
      "s3:List*",
    ]

    resources = ["*"]
    effect    = "Allow"
  }


}
