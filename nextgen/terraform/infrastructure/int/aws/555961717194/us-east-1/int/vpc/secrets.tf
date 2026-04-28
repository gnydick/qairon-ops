module "vpc_admin_secret" {
  source = "../../../../../../../templates/modules/aws/vpc_admin_secret/"
  role_arn = var.vpc_admin_role_arn
  secrets = var.vpc_admin_secrets
}