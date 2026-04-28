org             = "qairon"
dept            = "services"
environment     = "legacyint"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region = "us-west-2"

zone_id = "Z03078852HZQ9URSMWTU6"
vpc_ids = [
  "vpc-0f4806d98b2185d4c", #cicd,int-1
  "vpc-0bf00034b26b85348", #winbuilder
  "vpc-0ed5fcb3adc05e2db", #ego-ags-dev
  "vpc-0f10c447370df38fb", #int-2
  "vpc-00236d9335eaaeceb" #prod-1
]
