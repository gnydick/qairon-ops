variable "name" {}

variable "memory_size" {}
variable "image_uri" {}
variable "timeout" {}

variable "env_variables" {
  description = "Map of environment variables"
  type = map(string)
}

variable "role_arn" {
  description = "IAM Role arn assumed by lambda"
  type = string
}

variable "vpc_config_security_group_ids" {
  description = "Security groups which will be used for lambda"
  type = list(string)
}

variable "vpc_config_subnet_ids" {
  description = "Subnet ids which will be used to run lambda in"
  type = list(string)
}
