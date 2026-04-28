resource "local_file" "iam-policy" {
  content =templatefile("${path.module}/iam_policy.json",
           {
              CLUSTER_ARN = var.cluster_arn
              NODE_ROLE_ARN = var.node_role_arn
           })

  filename = "iam_policy.json"
}

resource "aws_iam_policy" "iam-policy" {
  policy = local_file.iam-policy.content
  name_prefix = "karpenter"
}

module "karpenter" {
  source = "../../modules/aws/serviceaccount_role"
  cluster_oidc_provider = var.cluster_oidc_provider
  cluster_oidc_provider_arn = var.cluster_oidc_provider_arn
  role_name = "Karpenter"
  sa = var.service_account
}

resource "aws_iam_role_policy_attachment" "iam-policy-attach" {
  policy_arn = aws_iam_policy.iam-policy.arn
  role = module.karpenter.role_name
}