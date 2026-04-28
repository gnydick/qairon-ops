output "jenkins_redirect_secrets" {
  value = module.secrets_jenkins_redirect.secrets
}

output "atlantis_master_secrets" {
  value = module.secrets_atlantis_master.secrets
}

output "atlantis_master_lambda_arn" {
  value = module.lambda_atlantis_master.arn
}