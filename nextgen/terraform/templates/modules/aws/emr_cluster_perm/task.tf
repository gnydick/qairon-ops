resource aws_emr_instance_group "task-instances" {
  cluster_id    = aws_emr_cluster.default.id
  instance_type = var.task_inst_config["instance_type"]
  name       = format("%s-instance-group", aws_emr_cluster.default.name)
  instance_count = var.task_inst_config["instance_count"]



  ebs_config {
    size                 = var.task_ebs_configs.size
    type                 = var.task_ebs_configs.type
    iops                 = var.task_ebs_configs.iops
#    throughput           = var.task_ebs_configs.throughput
    volumes_per_instance = var.task_ebs_configs.volumes_per_instance
  }

  ebs_optimized      = var.task_inst_config["ebs_optimized"]
  autoscaling_policy = var.task_inst_config["autoscaling_policy"]

}
