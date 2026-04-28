output "role_arn" {
  value = aws_iam_role.windows-builder-instance-role.arn
}

output "windows_builder_sg" {
  value = aws_security_group.windows-builder-sg.id
}

output "instance_profile" {
  value = aws_iam_instance_profile.windows-builder-instance-profile.id
}

output "instance_profile_arn" {
  value = aws_iam_instance_profile.windows-builder-instance-profile.arn
}

output "packer_secrets" {
  value = module.packer_secrets.secrets
}