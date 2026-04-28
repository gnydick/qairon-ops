output "xaccount-gamelift-ci-spoke-role_arn" {
  value = aws_iam_role.xaccount-gamelift-ci-spoke.arn
}
output "xaccount-gamelift-ci-spoke-role_name" {
  value = aws_iam_role.xaccount-gamelift-ci-spoke.name
}
output "dd-api-key-arn" {
  value = module.dd-api-key.secrets["dd-api-key"]
}

output "xaccount-eks-ci-spoke-role_arn" {
  value = aws_iam_role.xaccount-eks-ci-spoke.arn
}
output "xaccount-eks-ci-spoke-role_name" {
  value = aws_iam_role.xaccount-eks-ci-spoke.name
}
