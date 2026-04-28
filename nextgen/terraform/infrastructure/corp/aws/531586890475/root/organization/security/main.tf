module "security-ou" {
  source = "../../../../../../../templates/modules/aws/ou"
  name = "Security"
  parent = var.parent
}

module "member-account" {
  for_each = local.members
  source = "../../../../../../../templates/modules/aws/accounts"
  account_tags = {}
  email = each.value["email"]
  name = each.value["name"]
  role = each.value["role"]
  parent_id = module.security-ou.id
}