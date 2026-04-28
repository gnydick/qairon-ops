# for each emr application add appropriate tags so they show up on ec2 instances. etc.
# e.g. if yarn is installed, we put yarn_cluster: local.cluster_name so it matches up with yarn_cluster in datadog
provider "aws" {
  region = var.provider_region
  default_tags {
    tags = merge(local.global_snake_tags, {
      cluster_name: local.cluster_name,
      yarn_cluster: local.cluster_name,
      emr_version: local.emr_version,
      vpc_name: local.__vpc_name
    })
  }
}
