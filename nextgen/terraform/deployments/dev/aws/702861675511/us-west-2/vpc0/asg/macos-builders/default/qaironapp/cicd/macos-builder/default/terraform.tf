provider "aws" {
  region = var.provider_region
  default_tags {
     tags = merge(local.global_snake_tags, local.q_tags)
  }
}




