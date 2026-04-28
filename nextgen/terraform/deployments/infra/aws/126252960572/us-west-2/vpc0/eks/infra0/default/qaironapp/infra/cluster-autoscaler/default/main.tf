data "local_file" "iam-policy" {
  filename = "iam_policy.json"
}

resource "aws_iam_policy" "iam-policy" {
  policy = data.local_file.iam-policy.content
  name_prefix = "cluster-autoscaler"
}



module "cluster-autoscaler-sa" {
  source = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  role_name = "cluster-autoscaler"
  sa = var.service_account
}

resource "aws_iam_role_policy_attachment" "iam-policy-attach" {
  policy_arn = aws_iam_policy.iam-policy.arn
  role = module.cluster-autoscaler-sa.role_name
}