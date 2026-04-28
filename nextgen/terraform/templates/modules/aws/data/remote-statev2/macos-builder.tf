data "terraform_remote_state" "macos_builder" {
  backend = "s3"

  config = {
    key    = format("infrastructure/%s/aws/%s/%s/macos-builder", var.environment, data.aws_caller_identity.core-lib.account_id, var.region)
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}

