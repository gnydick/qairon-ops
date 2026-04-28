resource "aws_iam_role" "gen2-prod-role" {
  name_prefix        = "gen2-prod-room-rec"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "",
      "Effect": "Allow",
      "Principal": {
        "AWS": [
          "arn:aws:iam::204012647317:role/stack/room-recommender/veteran-20231128223005609400000001",
          "arn:aws:iam::204012647317:role/stack/room-recommender/rookie-20231128223119633400000001",
          "arn:aws:iam::204012647317:role/aws-reserved/sso.amazonaws.com/us-west-2/AWSReservedSSO_AWSPowerUserAccess_3c36293d786fb81b"
        ]
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}


data "aws_iam_policy_document" "allow-gen2-prod-role-access" {
  statement {
    actions   = ["s3:Get*", "s3:List*", "s3:ListBucket"]
    effect    = "Allow"
    resources = [
      "arn:aws:s3:::s3crrinputue1prod",
      "arn:aws:s3:::s3crrinputue1prod/*"
    ]
  }
}

resource "aws_iam_policy" "allow-gen2-prod-role-access" {
  policy = data.aws_iam_policy_document.allow-gen2-prod-role-access.json
}


resource "aws_iam_role_policy_attachment" "allow-gen2-prod-role-access" {
  policy_arn = aws_iam_policy.allow-gen2-prod-role-access.arn
  role       = aws_iam_role.gen2-prod-role.name
}
