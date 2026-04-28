config          = "default"
dept            = "de"
environment     = "prod"
org             = "imvu"
provider_region = "us-west-2"
region          = "us-west-2"
role = "access"
azs = [
  "us-west-2a",
  "us-west-2b",
  "us-west-2c",
  "us-west-2d"]
tfstate_region = "us-west-2"

secrets = [
  "ca.crt",
  "ca.key",
  "ta.key"
]

ga_listener_ports_from_to = {
  "31304" = "31304"
}
sa = "system:serviceaccount:security:ovpn-default"
