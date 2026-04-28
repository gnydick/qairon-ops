data "terraform_remote_state" "custom-routing-ga" {
  backend = "s3"

  config = {
    key    = format("infrastructure/%s/aws/%s/%s/custom-routing-ga", var.environment, data.aws_caller_identity.core-lib.account_id, var.region)
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}