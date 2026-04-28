data "aws_iam_policy_document" "allow-gen2-prod-role-access" {
  statement {
    actions   = ["s3:Get*", "s3:List*", "s3:ListBucket"]
    effect    = "Allow"
    resources = [
      "arn:aws:s3:::s3crrinputue1prod",
      "arn:aws:s3:::s3crrinputue1prod/*"
    ]
  }

  statement {
    actions = [
      "s3:Get*",
      "s3:List*",
      "s3:ListBucket",
      "s3:GetObject",
      "s3:DeleteObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts"
    ]
    effect    = "Allow"
    resources = [
      "arn:aws:s3:::s3crrue1prod",
      "arn:aws:s3:::s3crrue1prod/*",
      "arn:aws:s3:::s3crrue1backup",
      "arn:aws:s3:::s3crrue1backup/*",
      "arn:aws:s3:::s3crrue1prodbackup",
      "arn:aws:s3:::s3crrue1prodbackup/*"
    ]
  }
}

resource "aws_iam_policy" "allow-gen2-prod-role-access" {
  policy = data.aws_iam_policy_document.allow-gen2-prod-role-access.json
}


resource "aws_iam_role_policy_attachment" "allow-gen2-prod-role-access" {
  policy_arn = aws_iam_policy.allow-gen2-prod-role-access.arn
  role       = module.job.role_name
}
