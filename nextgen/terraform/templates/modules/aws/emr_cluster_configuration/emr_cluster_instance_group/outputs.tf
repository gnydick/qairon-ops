output "config" {
  value = {
    instance_count     = var.instance_count
    instance_type      = var.instance_type
    name               = var.name
    autoscaling_policy = var.autoscaling_policy
    ebs_configs        = var.ebs_configs
  }
}
