org             = "qairon"
dept            = "services"
environment     = "infra"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region = "us-west-2"

role_name = "windows_builder"
secret_arns = []
secrets = [
  "jenkins_swarm_agent_api_key",
  "jenkins_windows_user_account_password"
]