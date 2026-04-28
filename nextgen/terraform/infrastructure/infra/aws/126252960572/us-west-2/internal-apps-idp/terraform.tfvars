org             = "qairon"
dept            = "services"
environment     = "infra"
role            = "identity"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"

ident_pool_name = "internal-apps"
user_pool_name  = "internal-apps"


saml_config = {
  internal-portal-dev = {
    sso_iam_provider = "arn:aws:iam::702861675511:saml-provider/AWSSSO_d7ee290375f9b45b_DO_NOT_DELETE"
    slo_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/logout/NTMxNTg2ODkwNDc1X2lucy0wMWJkMWI1NzMyNzc5YjYx"
    sso_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/assertion/NTMxNTg2ODkwNDc1X2lucy0wMWJkMWI1NzMyNzc5YjYx"
    callback_url     = "https://internal-portal.dev.qairon.com/api/auth/v1/cognito"
  }
  internal-portal-qairondev = {
    sso_iam_provider = "arn:aws:iam::417738154227:saml-provider/AWSSSO_43db4272418bd9fd_DO_NOT_DELETE"
    slo_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/logout/NTMxNTg2ODkwNDc1X2lucy0wMTg5N2RmZTMxZGJiM2Ux"
    sso_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/assertion/NTMxNTg2ODkwNDc1X2lucy0wMTg5N2RmZTMxZGJiM2Ux"
    callback_url     = "https://internal-portal.qairondev.qairon.com/api/auth/v1/cognito"
  }
  internal-portal-qaironqa = {
    sso_iam_provider = "arn:aws:iam::417738154227:saml-provider/AWSSSO_43db4272418bd9fd_DO_NOT_DELETE"
    slo_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/logout/NTMxNTg2ODkwNDc1X2lucy02Yjg4ZTJmNWUyZWZhODFl"
    sso_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/assertion/NTMxNTg2ODkwNDc1X2lucy02Yjg4ZTJmNWUyZWZhODFl"
    callback_url     = "https://internal-portal.qaironqa.qairon.com/api/auth/v1/cognito"
  }
  internal-portal-qairon = {
    sso_iam_provider = "arn:aws:iam::923799771136:saml-provider/AWSSSO_646ef3d080839d79_DO_NOT_DELETE"
    slo_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/logout/NTMxNTg2ODkwNDc1X2lucy0wOTNiOTdiNjE3NWVmOGEz"
    sso_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/assertion/NTMxNTg2ODkwNDc1X2lucy0wOTNiOTdiNjE3NWVmOGEz"
    callback_url     = "https://internal-portal.prod.qairon.com/api/auth/v1/cognito"
  }
  internal-portal-qaironperf = {
    sso_iam_provider = "arn:aws:iam::132868707156:saml-provider/AWSSSO_8df57864fe6480c7_DO_NOT_DELETE"
    slo_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/logout/NTMxNTg2ODkwNDc1X2lucy1kMzA2NjM5MWVjY2U3OWY2"
    sso_redirect_url = "https://portal.sso.us-west-2.amazonaws.com/saml/assertion/NTMxNTg2ODkwNDc1X2lucy1kMzA2NjM5MWVjY2U3OWY2"
    callback_url     = "https://internal-portal.perf.qairon.com/api/auth/v1/cognito"
  }
}

# had to hardcode TODO maybe can lookup but didn't work so far

application_ready = true
sso_clients       = [
  "internal-portal-dev", "internal-portal-qairondev", "internal-portal-qaironqa", "internal-portal-qairon",
  "internal-portal-qaironperf"
]

user_pool_clients = ["engine-installer-dev"]
domain            = "internal-apps"

client_flows = {
  internal-portal-dev = {
    explicit_auth_flows = [
      "ALLOW_CUSTOM_AUTH",
      "ALLOW_REFRESH_TOKEN_AUTH",
      "ALLOW_USER_SRP_AUTH",
      "ALLOW_ADMIN_USER_PASSWORD_AUTH"
    ]
    oauth_flows     = ["code"]
    callback_url    = "https://internal-portal.dev.qairon.com/api/auth/v1/cognito"
    generate_secret = true
  }
  engine-installer-dev = {
    explicit_auth_flows = [
      "ALLOW_REFRESH_TOKEN_AUTH",
      "ALLOW_USER_SRP_AUTH"
    ]
    oauth_flows     = ["code"]
    callback_url    = "myapp://engine-installer"
    generate_secret = false
  }
  internal-portal-qairondev = {
    explicit_auth_flows = [
      "ALLOW_CUSTOM_AUTH",
      "ALLOW_REFRESH_TOKEN_AUTH",
      "ALLOW_USER_SRP_AUTH",
      "ALLOW_ADMIN_USER_PASSWORD_AUTH"
    ]
    oauth_flows     = ["code"]
    callback_url    = "https://internal-portal.qairondev.qairon.com/api/auth/v1/cognito"
    generate_secret = true
  }
  internal-portal-qaironqa = {
    explicit_auth_flows = [
      "ALLOW_CUSTOM_AUTH",
      "ALLOW_REFRESH_TOKEN_AUTH",
      "ALLOW_USER_SRP_AUTH",
      "ALLOW_ADMIN_USER_PASSWORD_AUTH"
    ]
    oauth_flows     = ["code"]
    callback_url    = "https://internal-portal.qaironqa.qairon.com/api/auth/v1/cognito"
    generate_secret = true
  }
  internal-portal-qairon = {
    explicit_auth_flows = [
      "ALLOW_CUSTOM_AUTH",
      "ALLOW_REFRESH_TOKEN_AUTH",
      "ALLOW_USER_SRP_AUTH",
      "ALLOW_ADMIN_USER_PASSWORD_AUTH"
    ]
    oauth_flows     = ["code"]
    callback_url    = "https://internal-portal.prod.qairon.com/api/auth/v1/cognito"
    generate_secret = true
  }
  internal-portal-qaironperf = {
    explicit_auth_flows = [
      "ALLOW_CUSTOM_AUTH",
      "ALLOW_REFRESH_TOKEN_AUTH",
      "ALLOW_USER_SRP_AUTH",
      "ALLOW_ADMIN_USER_PASSWORD_AUTH"
    ]
    oauth_flows     = ["code"]
    callback_url    = "https://internal-portal.perf.qairon.com/api/auth/v1/cognito"
    generate_secret = true
  }
}