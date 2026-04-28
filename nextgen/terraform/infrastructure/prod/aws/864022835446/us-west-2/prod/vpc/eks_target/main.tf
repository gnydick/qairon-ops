variable "mwaa_subnets" {
  default = ""
}

module "cluster" {
  source              = "../../../../../../../../templates/modules/aws/eks"
  vpc_id              = var.vpc_id
  private_subnets_ids = var.private_subnet_ids[var.eks_config["eks_cp_subnet_name"]]
  eks_config          = var.eks_config
  global_maps         = var.global_maps
  global_strings      = var.global_strings
  additional_control_subnets = var.additional_control_subnets
}


resource "aws_iam_role_policy_attachment" "xaccount-eks-ci-spoke" {
  for_each = module.eks-managed-nodegroup
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
  role = each.value.workers_role_name
}
