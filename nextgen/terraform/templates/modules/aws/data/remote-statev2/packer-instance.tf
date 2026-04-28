data "terraform_remote_state" "packer-instance" {
  backend = "s3"

  config = {
    key    = format("infrastructure/%s/aws/%s/%s/packer-instance", var.environment, data.aws_caller_identity.core-lib.account_id, var.region)
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}