data "terraform_remote_state" "shared-s3-artifacts" {
  backend = "s3"

  config = {
    key    = format("shared/%s/aws/%s/%s/%s/s3/artifacts", var.environment, data.aws_caller_identity.core-lib.account_id, var.region, var.vpc_name)
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}
