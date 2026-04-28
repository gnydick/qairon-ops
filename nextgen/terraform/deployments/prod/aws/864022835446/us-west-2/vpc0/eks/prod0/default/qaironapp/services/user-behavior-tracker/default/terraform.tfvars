org             = "qairon"
org_id          = "qairondev"
dept            = "services"
environment     = "int"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"

secrets = [
  "bigquery_private_key",
  "bigquery_private_key_id"
]

serviceaccount = "system:serviceaccount:org-qairondev:user-behavior-tracker-default"
roles_to_trust = []
max_duration_seconds = 43200
