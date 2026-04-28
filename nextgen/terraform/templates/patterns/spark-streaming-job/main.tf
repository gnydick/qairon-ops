module "streaming-job" {
  source                    = "../../modules/aws/serviceaccount_role"
  cluster_oidc_provider     = var.cluster_oidc_provider
  cluster_oidc_provider_arn = var.cluster_oidc_provider_arn
  role_name                 = var.role_name
  sa                        = var.service_account
}