module "content-ingestion" {
  source = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["dev0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["dev0"]
  role_name = "content-ingestion"
  sa = "system:serviceaccount:qairon-cicd:content-ingestion"
}

module "content-ingestion-qairon-api-secrets" {
  source = "../../../../../../../../../../../../../templates/modules/aws/custom_kms_sm_secret"
  role_arn = module.content-ingestion.role_arn
  kms_key_id = aws_kms_key.automation-key.id
  secrets = [ "api-content-publish-dev"]
}