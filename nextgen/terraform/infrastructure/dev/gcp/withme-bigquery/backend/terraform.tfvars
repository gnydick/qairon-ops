#--------------------------------------------------------------
# General
#--------------------------------------------------------------

# When using the GitHub integration, variables are not updated
# when checked into the repository, only when you update them
# via the web interface. When making variable changes, you should
# still check them into GitHub, but don't forget to update them
# in the web UI of the appropriate environment as well.

# terraform.tfstate file, so use caution
environment     = "dev"
config          = "default"
org             = "qairon"
region          = "us-west2"
provider_region = "us-west2"
dept            = "engineering"

#dynamodb_table
stream_enabled   = true
stream_view_type = "NEW_AND_OLD_IMAGES"
billing_mode     = "PAY_PER_REQUEST"
role             = "tfstate"
