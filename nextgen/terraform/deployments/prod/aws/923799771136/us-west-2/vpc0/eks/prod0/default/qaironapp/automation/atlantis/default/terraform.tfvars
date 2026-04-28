org             = "qairon"
dept            = "services"
environment     = "prod"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"

serviceaccount = "system:serviceaccount:qairon-automation:atlantis-default"
# it is a secret for storing bitbucket app-password in SecretsManager
secrets        = ["bitbucket_access_token"]




