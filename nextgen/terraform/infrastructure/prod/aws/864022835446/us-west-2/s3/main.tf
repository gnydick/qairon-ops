module "trel-poc" {
  source = "./trel-poc"
  account_id = data.aws_caller_identity.current.account_id
}
