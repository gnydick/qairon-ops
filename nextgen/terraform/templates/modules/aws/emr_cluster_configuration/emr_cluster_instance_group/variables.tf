variable "instance_count" { type = number }
variable "instance_type" { type = string }
variable "name" { type = string }
variable "autoscaling_policy" { type = string }
variable "ebs_configs" {
  type = object({
    iops                 = number
    size                 = number
    type                 = string
    throughput           = number
    volumes_per_instance = number
  })
}
