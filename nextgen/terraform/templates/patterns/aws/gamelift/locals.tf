locals {


  policies = toset([
    "arn:aws:iam::aws:policy/AWSResourceGroupsReadOnlyAccess",
    "arn:aws:iam::aws:policy/AmazonEC2ReadOnlyAccess",
    "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess",
    "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy",
    "arn:aws:iam::aws:policy/GameLiftGameServerGroupPolicy",
    "arn:aws:iam::aws:policy/ResourceGroupsandTagEditorReadOnlyAccess",

  ])
  log_group_names = toset([
    var.loggroup_name
  ])



  log_tag_overrides = {
    "role": var.gameserver_role,
    "dept": var.gameserver_dept
  }

  heavy_tags = [
  for k, v in var.global_maps.regional_tags : {
    "Key": k,
    "Value": v
  }
  ]

  log_tags = [
  for k, v in merge(var.global_maps.regional_tags, local.log_tag_overrides) : {
    "AttributeName": k,
    "AttributeValue": v
  }
  ]


  role_names = flatten([
  for org in var.orgs : [
    "GameLiftServiceRole-${org}"
  ]
  ])

  roles_policies = distinct(flatten([
  for policy in local.policies : [
  for role in local.role_names : {
    policy_arn = policy
    role_name = role
  }
  ]
  ]))

}
