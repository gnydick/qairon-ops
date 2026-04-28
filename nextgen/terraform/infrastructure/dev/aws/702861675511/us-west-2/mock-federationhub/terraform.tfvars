org             = "qairon"
dept            = "services"
environment     = "dev"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"

windows_tagged_secrets = ["jenkins-windows-user-password"]
macos_tagged_secrets   = ["jenkins-macos-user-password"]