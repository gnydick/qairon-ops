locals {
  id_provider_name             = format("SSO-%s", var.client_name)
  domain                       = var.domain
  supported_identity_providers = var.application_ready ? ["COGNITO", local.id_provider_name] : ["COGNITO"]
}

resource "random_id" "client-id" {
  byte_length = 32

  lifecycle {
    prevent_destroy = false
  }
}

resource "aws_cognito_user_pool_client" "internal-portal" {
  depends_on = [aws_cognito_identity_provider.aws-sso]
  count                                = var.application_ready ? 1 : 0
  name                                 = var.client_name
  user_pool_id                         = var.user_pool_id
  callback_urls                        = [var.saml_config["callback_url"]]
  supported_identity_providers         = local.supported_identity_providers
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["email", "openid", "phone"]
  allowed_oauth_flows_user_pool_client = true
  refresh_token_validity               = 30
  access_token_validity                = 60
  id_token_validity                    = 60
  generate_secret                      = var.client_flow.generate_secret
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

  explicit_auth_flows = var.client_flow.explicit_auth_flows

  prevent_user_existence_errors = "ENABLED"
}

resource "aws_cognito_identity_provider" "aws-sso" {
  count            = var.application_ready ? 1 : 0
  provider_details = {
    MetadataFile          = var.metadata_file
    SLORedirectBindingURI = var.saml_config["slo_redirect_url"]
    SSORedirectBindingURI = var.saml_config["sso_redirect_url"]
    IDPSignout            = false

  }

  attribute_mapping = {
    email              = "email"
    preferred_username = "username"
  }

  provider_name   = local.id_provider_name
  provider_type   = "SAML"
  idp_identifiers = []
  user_pool_id    = var.user_pool_id
}
