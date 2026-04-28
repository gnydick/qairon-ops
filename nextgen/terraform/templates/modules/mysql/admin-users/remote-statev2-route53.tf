
data "terraform_remote_state" "route53" {
  backend = "s3"

  config = {
    key    = format("infrastructure/%s/aws/%s/%s/route53", var.environment, var.account_id, var.region)
    bucket = format("terraform-state-backend-%s.s3-bucket", var.account_id)
    region = var.tfstate_region
  }
}
