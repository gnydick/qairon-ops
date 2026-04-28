###
# These EKS addons have to be installed only after creating EKS worker nodes. That's why they are moved out from EKS terraform module
# and they have depends_on parameter.
###
resource "aws_eks_addon" "coredns" {
  depends_on                  = [module.self-managed-nodegroup]
  count                       = var.nodegroup_configs != {} ? 1 : 0
  cluster_name                = var.eks_config.cluster_name
  addon_name                  = "coredns"
  addon_version               = var.eks_config.coredns_version
  resolve_conflicts_on_create = "OVERWRITE"
}

resource "aws_eks_addon" "ebs-csi-driver" {
  depends_on               = [module.self-managed-nodegroup]
  count                    = var.nodegroup_configs != {} && var.eks_config.enable_ebs_csi_driver ? 1 : 0
  cluster_name             = var.eks_config.cluster_name
  addon_name               = "aws-ebs-csi-driver"
  service_account_role_arn = module.csi-ebs-drive-role[0].role_arn
}

module "csi-ebs-drive-role" {
  count                     = var.nodegroup_configs != {} ? 1 : 0
  depends_on                = [module.self-managed-nodegroup]
  source                    = "../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider     = module.cluster.cluster_oidc_provider
  cluster_oidc_provider_arn = module.cluster.cluster_oidc_provider_arn
  role_name                 = "ebs-csi-driver"
  sa                        = "system:serviceaccount:kube-system:ebs-csi-controller-sa"
}

resource "aws_iam_role_policy_attachment" "csi-ebs-drive-role-attachement" {
  depends_on                = [module.self-managed-nodegroup]
  count      = var.nodegroup_configs != {} ? 1 : 0
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
  role       = module.csi-ebs-drive-role[0].role_name
}
