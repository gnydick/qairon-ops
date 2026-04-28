
//TODO maybe more or less permissions needed here? I (gabe) don't know
data "aws_iam_policy_document" "windows-builder-instance-policy" {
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

  statement {
    effect = "Allow"
    actions = [
      "ssm:PutParameter"
    ]
    resources = ["arn:aws:ssm:region:126252960572:parameter/EC2Rescue/Passwords/i-0c60e0e636545cab1"]
  }

  dynamic "statement" {
    for_each = var.secret_arns
    content {

        effect = "Allow"
        actions = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:ListSecrets"
        ]
        resources = [statement.value]
      }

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
      identifiers = ["arn:aws:iam::126252960572:role/xaccount-ec2-ci"]
    }
  }
}