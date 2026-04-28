# https://docs.aws.amazon.com/emr/latest/ManagementGuide/emr-plan-ha-applications.html
# https://docs.aws.amazon.com/emr/latest/ReleaseGuide/emr-670-release.html
# https://github.com/hashicorp/terraform-provider-aws/issues/23226
# https://docs.aws.amazon.com/emr/latest/ReleaseGuide/emr-release-components.html

data "aws_partition" "current" {}
data "aws_caller_identity" "core-lib" {}

locals {
  emr_policies = {
    emr_notebooks: ["AmazonElasticMapReduceEditorsRole.json", "AmazonS3FullAccessPolicy.json"],
    autoscaling: ["AmazonElasticMapReduceforAutoScalingRole.json"],
    cleanup: ["AmazonEMRCleanupPolicy.json"],
    emr_service: ["AmazonEMRServicePolicy_v2.json"],
    emrfs: []

  }
}

locals {
  # This dummy bootstrap action is needed because of terraform bug https://github.com/terraform-providers/terraform-provider-aws/issues/12683
  # When javax.jdo.option.ConnectionPassword is used in configuration_json then every plan will result in force recreation of EMR cluster.
  # To mitigate this issue dummy bootstrap action `echo` was introduced. It is executed with an argument of a hash generated from configuration.
  # This in tandem with lifecycle ignore_changes for `configurations_json` will only trigger EMR recreation when hash of configuration will change.
  bootstrap_action = concat(
#    [
#      {
#        path = "file:/bin/echo",
#        name = "Dummy bootstrap action re javax.jdo.option.ConnectionPassword",
#        args = [
#          md5(jsonencode(var.core_inst_config["autoscaling_policy"]))
#        ]
#      }
#    ],
    var.bootstrap_action
  )

  kerberos_attributes = {
    ad_domain_join_password              = var.kerberos_config["ad_domain_join_password"]
    ad_domain_join_user                  = var.kerberos_config["ad_domain_join_user"]
    cross_realm_trust_principal_password = var.kerberos_config["cross_realm_trust_principal_password"]
    kdc_admin_password                   = var.kerberos_config["kdc_admin_password"]
    realm                                = var.kerberos_config["realm"]
  }

}


data "aws_instance" "master" {


  filter {
    name   = "tag:aws:elasticmapreduce:instance-group-role"
    values = ["MASTER"]
  }

  filter {
    name   = "tag:aws:elasticmapreduce:job-flow-id"
    values = [aws_emr_cluster.default.id]
  }
}
