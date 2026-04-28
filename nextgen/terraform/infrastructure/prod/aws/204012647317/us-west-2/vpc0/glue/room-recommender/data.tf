locals {
  additional_role_arns = toset([
    element(
      tolist(data.aws_iam_roles.power-users.arns), 0
    )
  ])
  q_deployment_target_bin = local.emr_shared_set
  emr_shared_set = "default"
}

data "aws_iam_policy_document" "proxy-role-trust-policy" {
  statement {
    actions = ["sts:AssumeRole"]
    effect  = "Allow"
    principals {
      type        = "AWS"
      identifiers = local.additional_role_arns
    }
  }
}

data "aws_iam_policy_document" "proxy-role-policy" {
  statement {
    actions = ["sts:AssumeRole"]
    effect  = "Allow"

    resources = ["arn:aws:iam::*:role/stack/${local.cur_dir}/*"]

    condition {
      test     = "StringLike"
      variable = "sts:ExternalId"
      values   = ["arn:aws:iam::*:role/stack/${local.cur_dir}/*"]
    }
  }

  ## needed for interactive sessions so it can pass the job role to glue
  statement {
    actions = ["iam:PassRole"]
    effect  = "Allow"

    resources = ["arn:aws:iam::*:role/stack/${local.cur_dir}/*"]

    condition {
      test     = "StringLike"
      variable = "iam:PassedToService"
      values   = [
        "glue.amazonaws.com"
      ]
    }
  }


  ## extended permissions based on specific needs of the proxy role, here for making interactive sessions
  statement {
    actions = [
      "glue:CreateSession",
      "glue:GetClassifier*",
      "glue:Get*",
      "glue:RunStatement",
      "glue:CancelStatement"
    ]
    effect = "Allow"

    resources = [
      "arn:aws:glue:${var.region}:${data.aws_caller_identity.current.account_id}:catalog",
      "arn:aws:glue:${var.region}:${data.aws_caller_identity.current.account_id}:database/default",
      "arn:aws:glue:${var.region}:${data.aws_caller_identity.current.account_id}:table/default/e*1*",
      "arn:aws:glue:${var.region}:${data.aws_caller_identity.current.account_id}:connection/connection2",
      "arn:aws:glue:${var.region}:${data.aws_caller_identity.current.account_id}:session/*"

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
      "${module.stack.jobset_bucket_arns["scripts"]}/${var.job_name}",
      "${module.stack.jobset_bucket_arns["scripts"]}/${var.job_name}/*",
      "${module.stack.jobset_bucket_arns["logs"]}/${var.job_name}",
      "${module.stack.jobset_bucket_arns["logs"]}/${var.job_name}/*",
      "${module.stack.jobset_bucket_arns["data"]}/${var.job_name}",
      "${module.stack.jobset_bucket_arns["data"]}/${var.job_name}/*"
    ]
    effect = "Allow"
  }
  statement {
    actions = [
      "s3:GetObject",
      "s3:ListBucket",
      "s3:Get*"
    ]

    resources = [
      "${module.stack.jobset_bucket_arns["data"]}/input",
      "${module.stack.jobset_bucket_arns["data"]}/input/*"
    ]
    effect = "Allow"
  }
  statement {
    actions = [
      "s3:List*",
    ]

    resources = [module.stack.jobset_bucket_arns["data"], "${module.stack.jobset_bucket_arns["data"]}/*"]
    effect    = "Allow"
  }
  statement {
    actions = [
      "s3:List*",
    ]

    resources = ["*"]
    effect    = "Allow"
  }

}
