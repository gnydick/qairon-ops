locals {
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}



locals {
  shared     = slice(local.paths, length(local.paths)-7, length(local.paths)-1)
  shared_key = format("shared/%s/%s", join("/", local.shared), local.cur_dir)
  tenant_key = format("%s/%s", local.shared_key, local.cur_dir)
}
