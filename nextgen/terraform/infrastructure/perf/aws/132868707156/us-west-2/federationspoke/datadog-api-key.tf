module "dd-api-key" {
  source = "../../../../../../templates/modules/aws/sm_secret"
  role_arn = var.power_user_role_arn
  secrets = ["dd-api-key"]
}