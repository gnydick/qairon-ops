module "service-account" {
  source = "../../modules/aws/sa-iam-role-improved"
  cluster_oidc_provider = var.cluster_oidc_provider
  cluster_oidc_provider_arn = var.cluster_oidc_provider_arn
  role_name = "KafkaConnect"
  sa = var.service_account
  roles_to_trust = var.roles_to_trust
  max_session_duration =  var.max_session_duration
  source_policy_documents = []
}


module "service-account-secrets" {
  source = "../../modules/aws/sm_secret"
  role_arn = module.service-account.role_arn
  secrets = var.secrets
}

