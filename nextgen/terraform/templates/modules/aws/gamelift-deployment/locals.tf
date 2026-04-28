locals {


  policies = toset([
    "arn:aws:iam::aws:policy/AWSResourceGroupsReadOnlyAccess",
    "arn:aws:iam::aws:policy/AmazonEC2ReadOnlyAccess",
    "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess",
    "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy",
    "arn:aws:iam::aws:policy/GameLiftGameServerGroupPolicy",
    "arn:aws:iam::aws:policy/ResourceGroupsandTagEditorReadOnlyAccess",

  ])
  log_group_suffixes = toset([
    "metrics", "server", "startup"
  ])

  loggroup_name = format("%s.%s.%s", var.deployment_path_tags["app"], var.deployment_path_tags["stk"], var.deployment_path_tags["svc"])


  heavy_tags = [
  for k, v in var.global_maps.regional_tags : {
    "Key": k,
    "Value": v
  }
  ]

  log_tags = [
  for k, v in var.deployment_path_tags : {
    "AttributeName": k,
    "AttributeValue": v
  }
  ]



}
