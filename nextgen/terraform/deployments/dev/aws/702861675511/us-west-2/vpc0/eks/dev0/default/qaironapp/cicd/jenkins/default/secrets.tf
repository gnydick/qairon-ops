module "secrets" {
  source = "../../../../../../../../../../../../../templates/modules/aws/sm_secret"
  role_arn = data.terraform_remote_state.mock-hub.outputs.mock-hub-eks-role-arn
  secrets = var.secrets
}