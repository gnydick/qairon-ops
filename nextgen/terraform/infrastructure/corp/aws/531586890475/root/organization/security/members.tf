locals {
  members = {
    "audit" = {
      "name"  = "Audit"
      "email" = "aws-audit-mgmt@ops.tl"
      "role"  = "AWSServiceRoleForOrganizations"
    },
    "log_archive" = {
      "name"  = "Log Archive"
      "email" = "aws-log-archive-mgmt@ops.tl"
      "role"  = "AWSServiceRoleForOrganizations"
    },
  }
}