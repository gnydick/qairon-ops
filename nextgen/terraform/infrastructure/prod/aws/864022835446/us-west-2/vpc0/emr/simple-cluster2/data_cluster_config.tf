locals {
  cluster_config = {
    additional_info                   = ""
    applications                      = ["Hive"]
    availability_zones                = ["us-west-2a", "us-west-2b"]
    cluster_name                      = local.cur_dir
    custom_ami_id                     = data.aws_ami_ids.default.id
    ebs_root_volume_size              = 30
    keep_job_flow_alive_when_no_steps = "true"
    key_name                          = local.key_name
    release_label                     = "emr-6.9.0"
    scale_down_behavior               = "TERMINATE_AT_TASK_COMPLETION"
    step_concurrency_level            = 1
    subnet_id                         = local.subnet_ids[0]
    termination_protection            = "false"
    visible_to_all_users              = "true"
    primary_additional_sgs            = local.referenced_primary_additional_sgs
    secondary_additional_sgs          = local.referenced_secondary_additional_sgs
    log_bucket                    = local.shared_emr_log_bucket
  }
}
