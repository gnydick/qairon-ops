output "role_name" {
  value = aws_iam_role.packer-instance-role.name
}

output "role_arn" {
  value = aws_iam_role.packer-instance-role.arn
}

output "policy_arn" {
  value = aws_iam_policy.packer-instance-policy.arn
}

output "instance_profile_arn" {
  value = aws_iam_instance_profile.packer-instance-profile.arn
}

output "instance_profile_name" {
  value = aws_iam_instance_profile.packer-instance-profile.name
}


output "packer-instance-policy" {
  value = data.aws_iam_policy_document.packer-instance-policy.json
}

output "secrets" {
  value = module.secrets.secrets
}