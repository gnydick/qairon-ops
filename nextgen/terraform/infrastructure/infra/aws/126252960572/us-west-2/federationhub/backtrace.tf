module "backtrace" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  role_name = "backtrace"
  sa = "system:serviceaccount:default:backtrace"
}

module "backtrace-secrets" {
  source = "../../../../../../templates/modules/aws/sm_secret"
  role_arn = module.backtrace.role_arn
  secrets = ["backtrace-access-token"]
}