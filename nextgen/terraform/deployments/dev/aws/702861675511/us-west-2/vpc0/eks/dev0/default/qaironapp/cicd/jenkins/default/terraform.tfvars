org             = "qairon"
dept            = "services"
environment     = "dev"
role            = "cicd"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"





secrets = [
  "win_builder_sshpub",
  "qairon-builderforitunes",
  "bitbucket_app_password",
  "slack_token",
  "ios_beta_keychain_password",
  "astral_perforce_builder",
  "preforce_automation_credentials",
  "dev-jenkins-swarm-aws-sso-api-key"
]