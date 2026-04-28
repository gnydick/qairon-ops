resource "random_id" "client-id" {
  byte_length = 32

  lifecycle {
    prevent_destroy = false
  }
}

locals {
  id_provider_name             = "AWS-SSO"
  domain                       = var.domain
  supported_identity_providers = var.application_ready ? ["COGNITO", local.id_provider_name] : ["COGNITO"]
}


resource "aws_cognito_user_pool" "pool" {
  name                     = var.user_pool_name
  auto_verified_attributes = ["email"]
  mfa_configuration        = "ON"

  software_token_mfa_configuration {
    enabled = false
  }
  admin_create_user_config {
    allow_admin_create_user_only = false
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  schema {
    name                     = "email"
    attribute_data_type      = "String"
    developer_only_attribute = false
    mutable                  = false  # false for "sub"
    required                 = true # true for "sub"
    string_attribute_constraints {
      # if it is a string
      min_length = 0                 # 10 for "birthdate"
      max_length = 2048              # 10 for "birthdate"
    }
  }

  lifecycle {
    ignore_changes = [estimated_number_of_users]
  }
}



resource "aws_cognito_identity_provider" "aws-sso" {
  count            = var.application_ready ? 1 : 0
  provider_details = {
    MetadataFile          = var.metadata_file
    SLORedirectBindingURI = var.slo_redirect_url
    SSORedirectBindingURI = var.sso_redirect_url
    IDPSignout            = false

  }

  attribute_mapping = {
    email              = "email"
    preferred_username = "username"
  }

  provider_name   = local.id_provider_name
  provider_type   = "SAML"
  idp_identifiers = []
  user_pool_id    = aws_cognito_user_pool.pool.id
}

resource "aws_cognito_user_pool_client" "internal-portal" {
  count                                = var.application_ready ? 1 : 0
  depends_on                           = [aws_cognito_user_pool.pool, aws_cognito_identity_provider.aws-sso]
  name                                 = var.client_name
  user_pool_id                         = aws_cognito_user_pool.pool.id
  callback_urls                        = [format("https://%s.auth.us-west-2.amazoncognito.com", local.domain)]
  supported_identity_providers         = local.supported_identity_providers
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["email", "openid", "phone"]
  allowed_oauth_flows_user_pool_client = true
  refresh_token_validity               = 30
  access_token_validity                = 60
  id_token_validity                    = 60
  generate_secret                      = true
  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }

  read_attributes = [
    "address",
    "birthdate",
    "email",
    "email_verified",
    "family_name",
    "gender",
    "given_name",
    "locale",
    "middle_name",
    "name",
    "nickname",
    "phone_number",
    "phone_number_verified",
    "picture",
    "preferred_username",
    "profile",
    "updated_at",
    "website",
    "zoneinfo"
  ]

  write_attributes = [
    "address",
    "birthdate",
    "email",
    "family_name",
    "gender",
    "given_name",
    "locale",
    "middle_name",
    "name",
    "nickname",
    "phone_number",
    "picture",
    "preferred_username",
    "profile",
    "updated_at",
    "website",
    "zoneinfo"
  ]

  explicit_auth_flows = [
    "ALLOW_CUSTOM_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_SRP_AUTH",
  ]

  prevent_user_existence_errors = "ENABLED"
}


resource "aws_cognito_user_pool_domain" "portal-users" {
  lifecycle {
    create_before_destroy = false
  }
  domain       = local.domain
  user_pool_id = aws_cognito_user_pool.pool.id
}