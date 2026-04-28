
variable "fleet_config" {
  type = map(string)
}
variable "vpc_id" {
  type = string
}

variable "cidr" {
  type = string
}


variable "subnets" {
  type = set(string)
}

variable "regional_tags" {
 type = map(string)
}

variable "name" {
  type = string
}

variable "eks_sg" {
  type = string
}