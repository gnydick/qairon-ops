environment     = "prod"
config          = "default"
org             = "imvu"
dept            = "dataeng"
role            = "automation"
region          = "us-west-2"
provider_region = "us-west-2"

tfstate_region = "us-west-2"

configuration_names = ["TRINO-MAY23"]
domain_name         = "presto-prod.data.imvu.com"


configuration_to_domain = {
  "TRINO-MAY23": "presto-prod.data.imvu.com"
}
