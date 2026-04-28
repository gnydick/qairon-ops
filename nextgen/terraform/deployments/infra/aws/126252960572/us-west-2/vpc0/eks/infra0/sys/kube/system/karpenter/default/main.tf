module "karpenter-pattern" {
  source                    = "../../../../../../../../../../../../../templates/patterns/karpenter"
  cluster_oidc_provider     = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  region                    = var.region
  cluster_arn               = data.terraform_remote_state.vpc.outputs.cluster_arns["vpc0"]["infra0"]
  node_role_arn             = data.terraform_remote_state.vpc.outputs.eks_nodegroup_role_arns["vpc0"]["infra0"]["nodegroup0"]
  service_account           = "system:serviceaccount:kube-system:karpenter-default"
}