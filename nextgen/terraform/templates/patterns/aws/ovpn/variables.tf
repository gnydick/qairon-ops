variable "ga_listener_ports_from_to" {}
variable "sa" {}
variable "azs" {
  type = set(string)
}
variable "secrets" {
  type = set(string)
}
variable "vpc_id" {}
variable "cluster_oidc_provider_arn" {}
variable "cluster_oidc_provider" {}
variable "eks_node_sg_id" {}
