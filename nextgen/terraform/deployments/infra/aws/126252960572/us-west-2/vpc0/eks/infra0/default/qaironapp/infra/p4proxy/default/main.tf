module "p4proxy-sa" {
  source = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  role_name = "p4proxy"
  sa = "system:serviceaccount:qairon-infra:p4proxy-default"
}

