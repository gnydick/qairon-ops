provider "aws" {
  region = var.provider_region
  default_tags {
    tags = local.global_tags
  }
}

locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}
