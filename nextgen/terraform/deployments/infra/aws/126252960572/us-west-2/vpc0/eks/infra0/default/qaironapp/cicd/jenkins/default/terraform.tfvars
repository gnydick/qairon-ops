org             = "qairon"
dept            = "services"
environment     = "infra"
role            = "cicd"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"


ro_principal_identifiers = [
  "arn:aws:iam::417738154227:role/xaccount-eks-ci", #"int":
  "arn:aws:iam::702861675511:role/xaccount-eks-ci", # "dev"
  "arn:aws:iam::923799771136:role/xaccount-eks-ci", # "prod"
  "arn:aws:iam::132868707156:role/xaccount-eks-ci", # "perf"
]


secrets = [
  "win_builder_sshpub",
  "qairon-builderforitunes",
  "bitbucket_app_password",
  "slack_token",
  "ios_beta_keychain_password",
  "astral_perforce_builder",
  "preforce_automation_credentials",
  "infra-jenkins-swarm-aws-sso-api-key"
]
