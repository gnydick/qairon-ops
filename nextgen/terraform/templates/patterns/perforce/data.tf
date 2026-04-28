// TODO is this the right assume role policy? IIRC ec2 needs to be able to assume any role for an instance profile
data "aws_iam_policy_document" "assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}



data "aws_iam_policy_document" "publish_policy" {
  statement {
    actions = ["sns:Publish"]

    resources = [
      aws_sns_topic.system-alerts-topic.arn
    ]
  }
}

