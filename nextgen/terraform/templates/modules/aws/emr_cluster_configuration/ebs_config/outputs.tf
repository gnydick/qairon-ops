output "config" {
  value = {
    iops                 = var.iops
    size                 = var.size
    type                 = var.type
    throughput           = var.throughput
    volumes_per_instance = var.volumes_per_instance
  }
}
