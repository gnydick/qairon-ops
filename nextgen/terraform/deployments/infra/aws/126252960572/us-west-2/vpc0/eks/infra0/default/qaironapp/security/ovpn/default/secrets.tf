module "secrets" {
  source = "../../../../../../../../../../../../../templates/modules/aws/sm_secret"
  role_arn = module.service_account.role_arn
  secrets = var.secrets
}