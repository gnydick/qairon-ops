// TODO if this is changed to fargate, this assume role criteria will be different
module "mock-hub-atlantis-tf" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["dev0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["dev0"]
  role_name = "mock-hub-atlantis-tf"
  sa = "system:serviceaccount:automation:atlantis"
}



