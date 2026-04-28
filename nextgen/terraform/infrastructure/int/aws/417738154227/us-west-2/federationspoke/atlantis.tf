resource "aws_iam_role" "xaccount-atlantis-tf-spoke" {
  name = "xaccount-atlantis-tf"
  assume_role_policy = <<EOF
{
   "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::126252960572:role/xaccount-atlantis-tf"
      },
      "Action": "sts:AssumeRole",
      "Condition": {}
    }
  ]
}

EOF
}
// TODO need this updated from atlantis docs
//resource "aws_iam_policy" "xaccount-atlantis-tf-spoke"{
//  policy =<<EOF
//{
//
//}
//EOF
//}
//
//resource "aws_iam_role_policy_attachment" "xaccount-atlantis-tf-spoke" {
//  policy_arn = aws_iam_policy.xaccount-atlantis-tf-spoke.arn
//  role = aws_iam_role.xaccount-atlantis-tf-spoke.name
//}