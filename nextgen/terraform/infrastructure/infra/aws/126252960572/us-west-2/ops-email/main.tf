module "ops-email" {
  source = "../../../../../../templates/patterns/aws/automation-email"
  email  = var.domain_owner_email
  sending_enabled = false
  zone_id = data.terraform_remote_state.route53.outputs.public_ops_email_zone_id
  base_domain = data.terraform_remote_state.route53.outputs.public_ops_email_base_domain
  full_domain = data.terraform_remote_state.route53.outputs.public_ops_email_full_domain
}