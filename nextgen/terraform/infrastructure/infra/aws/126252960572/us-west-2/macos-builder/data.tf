//TODO maybe more or less permissions needed here? I (gabe) don't know
data "aws_iam_policy_document" "macos-builder-instance-policy" {
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject",
      "s3:PutObject",
      "s3:List*"
    ]
    resources = [
      data.terraform_remote_state.hub.outputs.artifact_repo_bucket_arn,
      "${data.terraform_remote_state.hub.outputs.artifact_repo_bucket_arn}/*"]
  }
}

// TODO is this the right assume role policy? IIRC ec2 needs to be able to assume any role for an instance profile
data "aws_iam_policy_document" "assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = [data.terraform_remote_state.hub.outputs.xaccount-ec2-role-arn]
    }
  }
}