module "atlantis" {
  source = "../../modules/aws/serviceaccount_role_plus"
  cluster_oidc_provider = var.cluster_oidc_provider
  cluster_oidc_provider_arn = var.cluster_oidc_provider_arn
  role_name = "Atlantis"
  sa = var.service_account
  policy_json = data.aws_iam_policy_document.policy
}

module "atlantis-secrets" {
  source = "../../modules/aws/sm_secret"
  role_arn = module.atlantis.role_arn
  secrets = var.secrets
}


data "aws_iam_policy_document" "policy" {
  statement {
    actions = [
      "*"
    ]
    effect    = "Allow"
    resources = [
      "*"
    ]
  }
}

