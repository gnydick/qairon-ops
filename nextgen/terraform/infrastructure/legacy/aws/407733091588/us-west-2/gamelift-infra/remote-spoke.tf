data "terraform_remote_state" "federationspoke" {
  backend = "s3"

  config = {
    key    = "infrastructure/legacy/aws/407733091588/us-west-2/federationspoke"
    bucket = "terraform-state-backend-407733091588.s3-bucket"
    region = var.tfstate_region
  }
}