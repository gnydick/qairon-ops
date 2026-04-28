  data "terraform_remote_state" "vpc" {
  backend = "s3"

  config = {
    key    = format("infrastructure/%s/aws/%s/%s/%s", var.environment, var.account_id, var.region, var.environment)
    bucket = format("terraform-state-backend-%s.s3-bucket", var.account_id)
    region = var.tfstate_region
  }
}

