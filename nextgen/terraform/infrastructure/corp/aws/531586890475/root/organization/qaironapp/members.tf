locals {
  members = {
    "qairon-legacy-dev" = {
      "name"  = "IMVU Ego Dev"
      "role"  = "AWSServiceRoleForOrganizations"
      "email" = "aws+ego+dev@imvu.com"
    },
    "qairon-legacy-prod" = {
      "name"  = "IMVU Ego Services"
      "role"  = "AWSServiceRoleForOrganizations"
      "email" = "aws+ego@imvu.com"
    },
    "qairon-infra" = {
      "name"  = "qairon Engineering"
      "role"  = "AWSServiceRoleForOrganizations"
      "email" = "qairon-engineering-aws@ops.tl"
    },
    "qairon-legacy-incrbld" = {
      "name"  = "qaironCiCdIncrediBuild"
      "role"  = "AWSServiceRoleForOrganizations"
      "email" = "qairon-cicd-incredibuild@ops.tl"
    },
    "qairon-dev" = {
      "name"  = "qaironDevEnv"
      "role"  = "AWSServiceRoleForOrganizations"
      "email" = "qairon-dev-env-aws@ops.tl"
    },
    "qairon-int" = {
      "name"  = "qaironIntEnv"
      "role"  = "AWSServiceRoleForOrganizations"
      "email" = "qairon-int-env-aws@ops.tl"
    },
    "qairon-perf" = {
      "name"  = "qaironPerf"
      "role"  = "AWSServiceRoleForOrganizations"
      "email" = "qairon-perf-aws@ops.tl"
    },
    "qairon-prod" = {
      "name"  = "qaironProdEnv"
      "role"  = "AWSServiceRoleForOrganizations"
      "email" = "qairon-prod-env-aws@ops.tl"
    }
  }
}