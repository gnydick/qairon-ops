module "qairon-sa-iam-role" {
  source                    = "../../modules/aws/serviceaccount_role"
  cluster_oidc_provider     = var.cluster_oidc_provider
  cluster_oidc_provider_arn = var.cluster_oidc_provider_arn
  role_name                 = "qairon"
  sa                        = var.serviceaccount
}


module "db" {
  for_each = var.rds_names
  source                  = "terraform-aws-modules/rds-aurora/aws"
  version                 = "~> 3.0"
  allowed_security_groups = [var.sg_id]
  name                    = format("qairon-%s", each.key)
  engine                  = var.aurora_engine
  engine_version          = var.aurora_engine_version
  instance_type           = var.aurora_instance_type

  vpc_id  = var.vpc_id
  subnets = var.rds_subnets

  replica_count = var.aurora_replica_count #4

  storage_encrypted   = true
  apply_immediately   = true
  monitoring_interval = 10

  db_parameter_group_name         = var.rds_param_group_name
  db_cluster_parameter_group_name = var.rds_cluster_param_group_name

  enabled_cloudwatch_logs_exports = var.enabled_cloudwatch_logs_exports
}


resource "aws_security_group_rule" "eks_out_to_rds" {
  for_each = var.rds_names
  from_port                = var.rds_port
  protocol                 = "tcp"
  security_group_id        = var.sg_id
  to_port                  = var.rds_port
  type                     = "egress"
  source_security_group_id = module.db[each.key].this_security_group_id
}
