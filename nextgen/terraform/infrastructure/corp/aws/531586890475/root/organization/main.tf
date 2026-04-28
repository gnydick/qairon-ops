provider "aws" {
  region = var.provider_region
  default_tags {
    tags = local.global_tags
  }
}

module "organization" {
  source = "../../../../../../templates/modules/aws/organization"
  global_maps = local.global_maps
  global_strings = local.global_strings
}


module "accounts" {
  for_each = var.accounts
  source = "../../../../../../templates/modules/aws/accounts"
  account_tags = var.account_tags[each.key]
  email = each.value.email
  name = each.value.name
  role = each.value.role
  parent_id = module.organization.roots[0].id

}


module "sandbox-ou" {
  source = "./sandbox"
  parent = module.organization.roots[0].id
}

module "security-ou" {
  source = "./security"
  parent = module.organization.roots[0].id
}

module "all-ou" {
  source = "./all"
  parent = module.organization.roots[0].id
}

module "qairon-ou" {
  source = "./qairon"
  parent = module.organization.roots[0].id
}

#
#module "data_engineering-ou" {
#  source = "./data_engineering"
#  parent = module.organization.roots[0].id
#}
#module "data_insight-ou" {
#  source = "./data_insight"
#  parent = module.organization.roots[0].id
#}
#module "inactive-ou" {
#  source = "./inactive"
#  parent = module.organization.roots[0].id
#}
#
#
#module "tl_metajuice-ou" {
#  source = "./tl_metajuice"
#  parent = module.organization.roots[0].id
#}
#module "vivox_live_audio-ou" {
#  source = "./vivox_live_audio"
#  parent = module.organization.roots[0].id
#}

#module "qairon_dmz-ou" {
#  source = "./qairon_dmz"
#  parent = module.organization.roots[0].id
#}
#module "qairon_sandbox-ou" {
#  source = "./qairon_sandbox"
#  parent = module.organization.roots[0].id
#}