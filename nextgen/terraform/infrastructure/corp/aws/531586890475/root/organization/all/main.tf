module "all-ou" {
  source = "../../../../../../../templates/modules/aws/ou"
  name = "All"
  parent = var.parent
}

module "member-account" {
  for_each = local.members
  source = "../../../../../../../templates/modules/aws/accounts"
  account_tags = {}
  email = each.value["email"]
  name = each.value["name"]
  role = each.value["role"]
  parent_id = module.all-ou.id
}