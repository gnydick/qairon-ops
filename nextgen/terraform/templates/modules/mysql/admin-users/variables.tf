variable "account_id" {}
variable "cur_dir" {}

variable "environment" {}
variable "region" {}
variable "shared_key" {}
variable "tfstate_region" {}
variable "vpc_name" {}
variable "admin_users" {
  type = set(string)
}
variable "admin_password_secret_id" {}
variable "root_password_secret_id" {}
variable "rds_root_user" {}
