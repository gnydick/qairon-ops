locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  cidr = data.terraform_remote_state.vpc.outputs.vpc_cidr["vpc0"]
}

module "fleets" {
  for_each = var.fleets
  source = "./../../../../../../templates/patterns/jenkins_fleet_template_macos"
  name = each.key
  fleet_config = var.fleet_configs[each.key]
  cidr = data.terraform_remote_state.vpc.outputs.vpc_cidr[var.fleet_configs[each.key]["vpc_name"]]
  subnets = data.terraform_remote_state.vpc.outputs.private_subnet_ids[var.fleet_configs[each.key]["vpc_name"]][var.fleet_configs[each.key]["subnet_name"]]
  vpc_id =  data.terraform_remote_state.vpc.outputs.vpc_ids[var.fleet_configs[each.key]["vpc_name"]]
  regional_tags = local.regional_tags
  eks_sg = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["infra0"]
}
