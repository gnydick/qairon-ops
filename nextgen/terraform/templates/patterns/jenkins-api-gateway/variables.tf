variable "role_name" {}
variable "tfstate_region" {}

variable "secrets" {
  type = set(string)
}
variable "jenkins_url" {}

variable "bb_hook_domain_name" {}

variable "vpc_id" {}


variable "vpc_link_sgs" {
  type = set(string)
}

variable "alb_arn" {}
variable "zone_domain" {}