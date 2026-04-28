data "terraform_remote_state" "shared" {
  backend = "s3"

  config = {
    key    = var.shared_key
    bucket = format("terraform-state-backend-%s.s3-bucket", var.account_id)
    region = var.tfstate_region
  }
}

