variable "variant" {}
variable "fleet_name" {}
variable "deployment_path" {}
variable "deployment_path_tags" {
  type = map(string)
}
variable "global_maps" {
  type = map(map(string))
}
variable "global_strings" {}
variable "game-lift-service-role-arn" {}