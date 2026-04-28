variable "host_resource_group_name" {}
variable "host_resource_stack_name" {}

variable "auto_release_host" {
  type = bool
  default = true
}

variable "auto_allocate_host" {
  type = bool
  default = true
}

variable "host_families" {
  type = set(string)
}

variable "license_configurations_arns" {
  type = set(string)
}
