resource "aws_iam_role" "xaccount-gamelift-ci-spoke" {
  name               = "xaccount-gamelift-ci"
  assume_role_policy = <<EOF
{
   "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::126252960572:role/xaccount-gamelift-ci"
      },
      "Action": "sts:AssumeRole",
      "Condition": {}
    }
  ]
}

EOF
}

resource "aws_iam_policy" "xaccount-gamelift-ci-spoke" {
  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "s3:GetObject"
            ],
            "Resource": "arn:aws:s3:::407733091588-build-input-artifacts.s3-bucket/*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "gamelift:CreateAlias",
                "gamelift:CreateBuild",
                "gamelift:CreateFleet",
                "gamelift:DeleteAlias",
                "gamelift:DeleteBuild",
                "gamelift:DeleteFleet",
                "gamelift:DescribeBuild",
                "gamelift:DescribeFleetAttributes",
                "gamelift:ListAliases",
                "gamelift:ListBuilds",
                "gamelift:ListFleets",
                "gamelift:PutScalingPolicy",
                "gamelift:UpdateFleetCapacity",
                "gamelift:UpdateFleetAttributes"
            ],
            "Resource": "*"
        }
    ]
}
EOF
}
#locals {
#  policies = toset([
#    "arn:aws:iam::aws:policy/AWSResourceGroupsReadOnlyAccess",
#    "arn:aws:iam::aws:policy/AmazonEC2ReadOnlyAccess",
#    "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess",
#    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess",
#    "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy",
#    "arn:aws:iam::aws:policy/GameLiftGameServerGroupPolicy",
#    "arn:aws:iam::aws:policy/ResourceGroupsandTagEditorReadOnlyAccess",
#
#  ])
#}



resource "aws_iam_role_policy_attachment" "xaccount-gamelift-ci-spoke" {
  policy_arn = aws_iam_policy.xaccount-gamelift-ci-spoke.arn
  role       = aws_iam_role.xaccount-gamelift-ci-spoke.name
}

resource "aws_iam_role_policy_attachment" "xaccount-gamelift-ci-spoke-ssm" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess"
  role       = aws_iam_role.xaccount-gamelift-ci-spoke.name
}


