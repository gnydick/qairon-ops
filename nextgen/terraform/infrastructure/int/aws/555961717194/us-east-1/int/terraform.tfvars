environment     = "int"
config          = "default"
org             = "imvu"
dept            = "de"
role            = "tfstate"
region          = "us-east-1"
provider_region = "us-east-1"




public_subnets = {
  "vpc0" = {
    "nat_gw" = ["PLACEHOLDER.0.0/28", "PLACEHOLDER.0.16/28", "PLACEHOLDER.0.32/28", "PLACEHOLDER.0.48/28"],
    "alb"    = ["PLACEHOLDER.0.128/26", "PLACEHOLDER.0.192/26", "PLACEHOLDER.0.64/26", "PLACEHOLDER.1.0/26"],
    "nlb"    = ["PLACEHOLDER.1.128/26", "PLACEHOLDER.1.192/26", "PLACEHOLDER.1.64/26", "PLACEHOLDER.2.0/26"]
  }
}

private_subnets = {
  "vpc0" = {
    "emr"      = ["PLACEHOLDER.16.0/20", "PLACEHOLDER.32.0/20", "PLACEHOLDER.48.0/20", "PLACEHOLDER.64.0/20"],
    "rds"      = ["PLACEHOLDER.2.128/26", "PLACEHOLDER.2.192/26", "PLACEHOLDER.2.64/26", "PLACEHOLDER.3.0/26"],
    "priv_nlb" = ["PLACEHOLDER.3.128/26", "PLACEHOLDER.3.192/26", "PLACEHOLDER.3.64/26", "PLACEHOLDER.4.0/26"],
    "priv_alb" = ["PLACEHOLDER.4.128/26", "PLACEHOLDER.4.192/26", "PLACEHOLDER.4.64/26", "PLACEHOLDER.5.0/26"]
  }
}

azs         = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d"]
vpc_configs = {
  "vpc0" = {
    name                 = "vpc0"
    enable_dns_support   = true,
    enable_dns_hostnames = true,
    cidr                 = "PLACEHOLDER.0.0/16"
  }
}


extra_subnet_tags = {
  vpc0 = {
    "nat_gw"   = {},
    "alb"      = {},
    "nlb"      = {},
    "emr"      = {},
    "rds"      = {},
    "priv_nlb" = {},
    "priv_alb" = {}

  }
}

vpc_admin_secrets = [
  "rds_root_password"
]
vpc_admin_role_arn = "arn:aws:iam::555961717194:role/aws-reserved/sso.amazonaws.com/us-east-1/AWSReservedSSO_AWSAdministratorAccess_bed1adb618313092"
