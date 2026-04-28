output "role_arn" {
  value = aws_iam_role.macos-builder-instance-role.arn
}

output "macos_builder_sg" {
  value = aws_security_group.macos-builder-sg.id
}

output "macos_builder_instance_profile_arn" {
  value = aws_iam_instance_profile.macos-builder-instance-profile.arn
}

output "macos_builder_instance_profile_name" {
  value = aws_iam_instance_profile.macos-builder-instance-profile.name
}

output "secrets" {
  value = module.secrets.secrets
}