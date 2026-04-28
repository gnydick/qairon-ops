module "testflight" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  role_name = "testflight"
  sa = "system:serviceaccount:default:testflight"
}

module "testflight-secrets" {
  source = "../../../../../../templates/modules/aws/sm_secret"
  role_arn = module.testflight.role_arn
  secrets = ["iss", "kid", "key", "qairon_appstore_upload", "imvu_appstore_upload"]
}