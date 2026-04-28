#resource "aws_route53_record" "helix-dns" {
#  depends_on = [module.p4d-installation]
#  name    = "perforce"
#  type    = "A"
#  zone_id = data.terraform_remote_state.route53.outputs.public_hosted_zone_id
#  ttl     = 60
#  records = [
#    module.p4d-installation.helix_eip_public
#  ]
#}
#
#module "p4d-installation" {
#  source             = "../../../../../../../../../../../../../templates/patterns/perforce"
#  p4d_public_subnet0 = data.terraform_remote_state.vpc.outputs.public_subnet_cidrs["vpc0"]["perforce"][0]
#  access_cidrs        = var.access_cidrs
#  case_sensitivity   = var.case_sensitivity
#
#  depot_volume_size = var.depot_volume_size
#  enable_backups    = var.enable_backups
#  enable_swarm      = var.enable_swarm
#  environment       = var.environment
#  global_maps       = local.global_maps
#  global_strings    = local.global_strings
#
#  key_pair_name        = var.key_pair_name
#  log_volume_size      = var.log_volume_size
#  metadata_volume_size = var.metadata_volume_size
#  name                 = var.name
#  notification_email   = var.notification_email
#
#  p4d_instance_type   = var.p4d_instance_type
#  swarm_instance_type = var.swarm_instance_type
#
#  swarm_root_volume_size = var.swarm_root_volume_size
#  vpc_cidr               = data.terraform_remote_state.vpc.outputs.vpc_cidr["vpc0"]
#  p4d_public_subnet0id   = data.terraform_remote_state.vpc.outputs.public_subnet_ids["vpc0"]["perforce"][0]
#  vpc_id                 = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
#
#  region  = "us-west-2"
#  volumes = var.volumes
#  ssh_access_cidrs = var.ssh_access_cidrs
#}
