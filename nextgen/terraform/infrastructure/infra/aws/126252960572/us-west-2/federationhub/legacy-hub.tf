resource "aws_iam_role" "xaccount-s3-ci-spoke" {
  name = "xaccount-s3-ci"
  assume_role_policy = <<EOF
{
   "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::407733091588:user/build"
      },
      "Action": "sts:AssumeRole",
      "Condition": {}
    }
  ]
}

EOF
}

resource "aws_iam_policy" "xaccount-s3-ci-spoke"{
  policy =<<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "s3:GetObject"
            ],
            "Resource": "${module.artifact_repo.bucket_arn}/*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "s3:*"
            ],
            "Resource": [ "arn:aws:s3:::407733091588-build-input-artifacts.s3-bucket",
                          "arn:aws:s3:::407733091588-build-input-artifacts.s3-bucket/*"
]
        }
    ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "xaccount-s3-ci-spoke" {
  policy_arn = aws_iam_policy.xaccount-s3-ci-spoke.arn
  role = aws_iam_role.xaccount-s3-ci-spoke.name
}