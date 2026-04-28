org = "qairon"
dept = "services"
environment = "dev"
role = "automation"
config = "default"
region = "us-west-2"
provider_region = "us-west-2"
tfstate_region = "us-west-2"
azs = [
  "us-west-2a",
  "us-west-2b",
  "us-west-2c",
  "us-west-2d"]


key_name = "dev-vpc0-windows-builders"

secrets = [
  "perforce_credentials",
  "app_store_upload",
  "astral-macos-appstore-uat-sign-dev",
  "astral-macos-keychain-uat-sign-dev"]


builder_configs = {
  incrbld = {
    builders = 1
    ami = "ami-0a480979497903c59"
    instance_type = "r5ad.4xlarge"
  }
  gpu-incrbld = {
    builders = 1
    ami = "ami-01d97eb7a31ba40fc"
    instance_type = "g4ad.4xlarge"
  }
}


