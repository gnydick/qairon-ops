output "xaccount-role-arn" {
  value = module.xaccount-eks-ci.role_arn
}

output "xaccount-role-name" {
  value = module.xaccount-eks-ci.role_name
}

output "xaccount-eks-role-arn" {
  value = module.xaccount-eks-ci.role_arn
}

output "xaccount-eks-role-name" {
  value = module.xaccount-eks-ci.role_name
}

output "xaccount-ec2-role-arn" {
  value = module.xaccount-ec2-ci.role_arn
}

output "xaccount-ec2-role-name" {
  value = module.xaccount-ec2-ci.role_name
}

output "xaccount-gamelift-role-arn" {
  value = module.xaccount-gamelift-ci.role_arn
}

output "xaccount-gamelift-role-name" {
  value = module.xaccount-gamelift-ci.role_name
}

output "artifact_repo_bucket_arn" {
  value = module.artifact_repo.bucket_arn
}

output "artifact_repo_bucket_name" {
  value = module.artifact_repo.bucket_name
}

output "testflight-role-arn" {
  value = module.testflight.role_arn
}

output "testflight-role-name" {
  value = module.testflight.role_name
}

output "testflight-secrets" {
  value = module.testflight-secrets.secrets
}

output "backtrace-role-arn" {
  value = module.backtrace.role_arn
}

output "backtrace-role-name" {
  value = module.backtrace.role_name
}

output "backtrace-secrets" {
  value = module.backtrace-secrets.secrets
}

output "instabug-role-arn" {
  value = module.instabug.role_arn
}

output "instabug-role-name" {
  value = module.instabug.role_name
}

output "instabug-secrets" {
  value = module.instabug-secrets.secrets
}
