#module "builders" {
#  for_each        = var.builder_types
#  source          = "./builder"
#  azs             = var.azs
#  key_name        = var.key_name
#  config          = var.config
#  dept            = var.dept
#  environment     = var.environment
#  org             = var.org
#  provider_region = var.provider_region
#  region          = var.region
#  role            = var.role
#  tfstate_region  = var.tfstate_region
#  builder_config  = var.builder_configs[each.key]
#  builder_type    = each.key
#}
#
#module "secrets" {
#  source   = "../../../../../../../../../../../../../templates/modules/aws/sm_secret"
#  role_arn = data.terraform_remote_state.windows_builder.outputs.role_arn
#  secrets  = var.secrets
#}
