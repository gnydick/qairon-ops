
locals {
  additional_control_subnets = flatten(toset([
    for i in var.additional_control_classes  :  module.networking.private_subnet_cidrs[i]
  ]))

}
