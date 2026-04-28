module "user-behavior-tracker-pattern" {
  source = "../../../../../../../../../../../../../templates/patterns/user-behavior-tracker"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["int0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["int0"]
  region = var.region
  secrets = var.secrets
  service_account = var.serviceaccount
  roles_to_trust            = var.roles_to_trust
  max_session_duration      = var.max_duration_seconds
}


