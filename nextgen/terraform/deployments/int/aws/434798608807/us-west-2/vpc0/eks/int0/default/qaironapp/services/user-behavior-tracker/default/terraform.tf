provider "aws" {
  region = var.provider_region
  default_tags {
    tags = merge(local.global_tags, { "deployment_id" : replace(split("${local.terraform_base_dir}/", path.cwd)[1], "/", ":") }, {
      "org_id" : "qairondev"
    })
  }
}
