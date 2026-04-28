resource "aws_iam_role" "p4d-role" {
  name_prefix         = "p4d-"
  assume_role_policy  = data.aws_iam_policy_document.assume_role_policy.json
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    aws_iam_policy.allow-publish.arn
  ]
}


resource "aws_iam_policy" "allow-publish" {
  policy = data.aws_iam_policy_document.publish_policy.json
}

resource "aws_iam_instance_profile" "p4d-iam-profile" {
  name_prefix = "p4d-profile-"
  role = aws_iam_role.p4d-role.name
}

output "p4d-instance-profile-arn" {
  value = aws_iam_instance_profile.p4d-iam-profile.arn
}

output "p4d-ec2-iam-role-arn" {
  value = aws_iam_role.p4d-role.arn
}

output "p4d-ec2-iam-role-name" {
  value = aws_iam_role.p4d-role.name
}