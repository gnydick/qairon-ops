output "x_info_message" {
  value = <<MSG
Note: second part of terraform deployment for jenkins localed at:
nextgen/terraform/second_deployments/dev/aws/702861675511/us-west-2/vpc0/eks/dev0/qairon/cicd/jenkins/default
Apply it after deploy of Jenkins Helm Chart.
MSG
}

output "secrets" {
  value = module.secrets.secrets
}

output "secret_arn"{
  value = aws_secretsmanager_secret.jenkins-api-key.arn
}

output "secret_id" {
  value = aws_secretsmanager_secret.jenkins-api-key.id
}
output "kms_key_alias" {
  value = aws_kms_alias.automation-key-alias.name
}

output "kms_key_arn" {
  value = aws_kms_key.automation-key.arn
}

output "kms_key_id" {
  value = aws_kms_key.automation-key.id
}