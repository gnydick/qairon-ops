org             = "qairon"
dept            = "services"
environment     = "infra"
role            = "cicd"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"
azs             = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]

endpoint_service_principals = [
  "arn:aws:iam::417738154227:root",
  "arn:aws:iam::702861675511:root",
  "arn:aws:iam::923799771136:root",
  "arn:aws:iam::132868707156:root",
  "arn:aws:iam::126252960572:root",
  "arn:aws:iam::407733091588:root",
  "arn:aws:iam::864022835446:root",
  "arn:aws:iam::434798608807:root",
  "arn:aws:iam::555961717194:root"
]

