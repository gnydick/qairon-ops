org = "qairon"
dept = "services"
environment = "infra"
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


key_name = "infra-vpc0-windows-builders"

secrets = [
  "perforce_credentials",
  "app_store_upload",
  "astral-macos-appstore-uat-sign-infra",
  "astral-macos-keychain-uat-sign-infra",
  "astral-android-keystore",
  "astral-android-keystore-credentials",
  "imvu-playground-android-keystore",
  "imvu-playground-android-keystore-credentials"
]


builder_configs = {
  incrbld = {
    builders = 0
    ami = "ami-0a480979497903c59"
    instance_type = "r5ad.4xlarge"
    volume_size = 2048
    tags = {
      Fleet = "none"
    }
  }

  gpu-incrbld = {
    builders = 0
    ami = "ami-01d97eb7a31ba40fc"
    instance_type = "g4ad.4xlarge"
    volume_size = 2048
    tags = {
      Fleet = "none"
    }
  }

  incrbld-green = {
    builders = 0
    ami = "ami-0aed8962a7ae4b0b9"
    instance_type = "r5a.xlarge"
    volume_size = 2048
    tags = {
      Fleet = "green"
    }
  }

  gpu-incrbld-green = {
    builders = 0
    ami = "ami-047d8170d1a323a0e"
    instance_type = "g4ad.2xlarge"
    volume_size = 2048
    tags = {
      Fleet = "green"
    }
  }

  incrbld-blue = {
    builders = 0
    ami = "ami-0cb8d2922e229cfac"
    instance_type = "r5a.xlarge"
    volume_size = 3072
    tags = {
      Fleet = "blue"
    }
  }

  gpu-incrbld-blue = {
    builders = 0
    ami = "ami-096210c7d71db7f56"
    instance_type = "g4ad.4xlarge"
    volume_size = 3072
    tags = {
      Fleet = "blue"
    }
  }

}

builder_types = ["gpu-incrbld", "incrbld", "incrbld-green", "incrbld-blue", "gpu-incrbld-green", "gpu-incrbld-blue"]
