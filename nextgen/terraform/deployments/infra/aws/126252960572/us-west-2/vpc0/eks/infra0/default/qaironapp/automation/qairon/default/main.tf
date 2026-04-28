variable "jenkins_role_arn" {
  default = ""
}
module "qairon" {
  source = "../../../../../../../../../../../../../templates/patterns/qairon"
  cluster_arn = data.terraform_remote_state.vpc.outputs.cluster_arns["vpc0"]["infra0"]
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  region = var.region
  sg_id = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
  rds_subnets = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["rds"]
  vpc_id = local.vpc_id
  aurora_engine =var.aurora_engine
  aurora_engine_version =var.aurora_engine_version
  aurora_instance_type =var.aurora_instance_type
  aurora_replica_count =var.aurora_replica_count
  enabled_cloudwatch_logs_exports = var.enabled_cloudwatch_logs_exports
  rds_cluster_param_group_name = var.rds_cluster_param_group_name
  rds_param_group_name = var.rds_param_group_name
  rds_names = var.rds_names
  rds_port = var.rds_port
  serviceaccount = var.serviceaccount
}

