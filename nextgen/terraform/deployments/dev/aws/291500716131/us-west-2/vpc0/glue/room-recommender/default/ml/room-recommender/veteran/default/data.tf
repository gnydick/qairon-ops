data "aws_iam_roles" "power-users" {
  name_regex  = "AWSReservedSSO_AWSPowerUserAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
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
    actions   = ["sts:AssumeRole"]
    effect    = "Allow"
    resources = [module.job.role_arn]
  }
  statement {
    actions = ["iam:PassRole"]
    effect  = "Allow"

    resources = [module.job.role_arn]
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
      "glue:CreateSession",
      "glue:GetClassifier*",
      "glue:Get*",
      "glue:RunStatement",
      "glue:List*"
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
      "${data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["scripts"]}/${local.service}",
      "${data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["scripts"]}/${local.service}/*",
      "${data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["logs"]}/${local.service}",
      "${data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["logs"]}/${local.service}/*",
      "${data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["data"]}/${local.service}",
      "${data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["data"]}/${local.service}/*"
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
      "${data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["data"]}/input",
      "${data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["data"]}/input/*"
    ]
    effect = "Allow"
  }
  statement {
    actions = [
      "s3:List*",
    ]

    resources = [
      data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["data"],
      "${data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns["data"]}/*"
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
