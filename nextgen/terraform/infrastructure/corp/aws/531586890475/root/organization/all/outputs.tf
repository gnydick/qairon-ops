output "ou_id" {
  value = module.all-ou.id
}

output "member_ids" {
  value = tomap({
    for k, v in module.member-account : k => v.org_ou_self_id
  })
}

output "all-ou-parent_id" {
  value = var.parent
}