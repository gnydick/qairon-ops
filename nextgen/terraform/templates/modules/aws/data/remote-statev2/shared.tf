data "terraform_remote_state" "shared" {
  backend = "s3"

  config = {
    key    = local.shared_key
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}

