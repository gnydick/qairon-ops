output "role_name" {
  value = module.packer.role_name
}

output "role_arn" {
  value = module.packer.role_arn
}

output "policy_arn" {
  value = module.packer.policy_arn
}

output "instance_profile_arn" {
  value = module.packer.instance_profile_arn
}

output "instance_profile_name" {
  value = module.packer.instance_profile_name
}

output "bucket_name_arn" {
  value = module.packer_instance_bucket.bucket_arn
}

output "bucket_name" {
  value = module.packer_instance_bucket.bucket_name
}

output "license_configuration_arn" {
  value = aws_licensemanager_license_configuration.license_configuration.arn
}

output "host_resource_group_arn" {
  value = module.host_resource_group.host_resource_group_arn
}

output "secrets" {
  value = module.packer.secrets
}

locals {
  test_policy_doc = module.packer.packer-instance-policy
}
