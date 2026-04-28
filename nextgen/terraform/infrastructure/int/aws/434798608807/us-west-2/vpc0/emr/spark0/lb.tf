module "app-load-balancer" {
  source = "../../../../../../../../templates/modules/aws/emr_cluster_alb"
  additional_master_sg_ids = data.terraform_remote_state.shared.outputs.additional_master_security_groups
  cert_domain = local.cert_domain
  cluster_name = local.cluster_name
  lb_subnet_accessor_cidrs = local.lb_accessor_subnet_cidrs
  lb_subnet_ids = local.priv_alb_subnet_ids
  managed_master_service_group = data.terraform_remote_state.shared.outputs.managed_master_sg_id
  managed_slave_service_group = data.terraform_remote_state.shared.outputs.managed_slave_sg_id
  master_public_dns = module.spark0_cluster.master_public_dns
  route53_public_zone_id = data.terraform_remote_state.route53.outputs.public_hosted_zone_ids[local.dns_domain]
  route53_zone_id = data.terraform_remote_state.route53.outputs.private_hosted_zone_ids[local.dns_domain]
  vpc_id = local.vpc_id
  cluster_id = module.spark0_cluster.cluster_id
  target_protocol = var.target_protocol
}
