locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

module "ovpn" {
  source = "../../../../../../../../../../../../../templates/patterns/aws/ovpn"
  azs    = var.azs
  ga_listener_ports_from_to = var.ga_listener_ports_from_to
  sa = var.sa
  secrets = var.secrets
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["prod0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["prod0"]
  eks_node_sg_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["prod0"]
}


