variable "service_name" {}
variable "vpc_id" {}
variable "subnet_ids" {
  type = set(string)
}
variable "name" {}