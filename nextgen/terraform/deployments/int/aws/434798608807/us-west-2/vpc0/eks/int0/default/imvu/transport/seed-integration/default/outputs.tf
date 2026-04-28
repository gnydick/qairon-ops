output "repair_iam_role_arn" {
  value = module.repair-sa.role_arn
}

output "seed_iam_role_arn" {
  value = module.seed-sa.role_arn
}

output "repair_iam_role_name" {
  value = module.repair-sa.role_name
}

output "seed_iam_role_name" {
  value = module.seed-sa.role_name
}
