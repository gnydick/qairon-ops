variable "role_arns" {
  type = set(string)
}
variable "secrets" {
  type = set(string)
}
variable "tags" {
  default = {}
}