org             = "qairon"
dept            = "services"
environment     = "infra"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"

role_name = "macos_builder"

secrets = [
  "astral_dev_cert",
  "astral_dist_cert",
  "perforce_credentials",
  "appstore_secret",
  "appstore_upload",
  "imvu_dist_cert",
  "imvu_appstore_upload",
  "qairon_appstore_upload"
]

license_configuration_count = 10
