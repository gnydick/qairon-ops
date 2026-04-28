locals {
  master_ebs = ({
    for k, v in var.master_ebs_configs : k => ({iops = module.master_ebs[k].config.iops, size = module.master_ebs[k].config.size, type = module.master_ebs[k].config.type, throughput = module.master_ebs[k].config.throughput, volumes_per_instance = module.master_ebs[k].config.volumes_per_instance})
  })

  core_ebs = ({
    for k, v in var.core_ebs_configs : k => ({iops = module.core_ebs[k].config.iops, size = module.core_ebs[k].config.size, type = module.core_ebs[k].config.type, throughput = module.core_ebs[k].config.throughput, volumes_per_instance = module.core_ebs[k].config.volumes_per_instance})
  })

  task_ebs = ({
    for k, v in var.task_ebs_configs : k => ({iops = module.task_ebs[k].config.iops, size = module.task_ebs[k].config.size, type = module.task_ebs[k].config.type, throughput = module.task_ebs[k].config.throughput, volumes_per_instance = module.task_ebs[k].config.volumes_per_instance})
  })
}
