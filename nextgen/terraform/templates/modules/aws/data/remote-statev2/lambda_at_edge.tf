data "terraform_remote_state" "lambda" {
  backend = "s3"

  config = {
    key    = format("infrastructure/%s/aws/%s/%s/lambda_at_edge", var.environment, data.aws_caller_identity.core-lib.account_id, var.global_service_tfstate_region)
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}