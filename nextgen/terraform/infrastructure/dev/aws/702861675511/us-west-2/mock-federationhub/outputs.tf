output "mock-hub-role-arn" {
  value = module.mock-hub-eks-ci.role_arn
}

output "mock-hub-role-name" {
  value = module.mock-hub-eks-ci.role_name
}

output "mock-hub-eks-role-arn" {
  value = module.mock-hub-eks-ci.role_arn
}

output "mock-hub-eks-role-name" {
  value = module.mock-hub-eks-ci.role_name
}

output "mock-hub-ec2-role-arn" {
  value = module.mock-hub-ec2-ci.role_arn
}

output "mock-hub-ec2-role-name" {
  value = module.mock-hub-ec2-ci.role_name
}

output "mock-hub-gamelift-role-arn" {
  value = module.mock-hub-gamelift-ci.role_arn
}

output "mock-hub-gamelift-role-name" {
  value = module.mock-hub-gamelift-ci.role_name
}

output "artifact_repo_bucket_arn" {
  value = module.artifact_repo.bucket_arn
}

output "artifact_repo_bucket_name" {
  value = module.artifact_repo.bucket_name
}

output "mock-hub-testflight-role-arn" {
  value = module.testflight.role_arn
}

output "mock-hub-testflight-role-name" {
  value = module.testflight.role_name
}

output "mock-hub-testflight-secrets" {
  value = module.testflight-secrets.secrets
}

output "mock-hub-backtrace-role-arn" {
  value = module.backtrace.role_arn
}

output "mock-hub-backtrace-role-name" {
  value = module.backtrace.role_name
}

output "mock-hub-backtrace-secrets" {
  value = module.backtrace-secrets.secrets
}

output "mock-hub-instabug-role-arn" {
  value = module.instabug.role_arn
}

output "mock-hub-instabug-role-name" {
  value = module.instabug.role_name
}

output "mock-hub-instabug-secrets" {
  value = module.instabug-secrets.secrets
}