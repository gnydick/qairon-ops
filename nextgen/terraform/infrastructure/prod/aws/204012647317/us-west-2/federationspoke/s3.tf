resource "aws_iam_role" "xaccount-s3-ci-spoke" {
  name = "xaccount-s3-ci"
  assume_role_policy = <<EOF
{
   "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::126252960572:role/xaccount-eks-ci"
      },
      "Action": "sts:AssumeRole",
      "Condition": {}
    }
  ]
}

EOF
}

resource "aws_iam_policy" "xaccount-s3-ci-spoke"{
  name_prefix = "xaccount-s3-ci-spoke-"
  policy =<<EOF
{
  "Statement": [
    {
      "Action": [
        "s3:*"
      ],
      "Effect": "Allow",
      "Resource": [
        "arn:aws:s3:::*"
      ]
    }
  ],
  "Version": "2012-10-17"
}
EOF
}



resource "aws_iam_role_policy_attachment" "xaccount-s3-ci-spoke" {
  policy_arn = aws_iam_policy.xaccount-s3-ci-spoke.arn
  role = aws_iam_role.xaccount-s3-ci-spoke.name
}
