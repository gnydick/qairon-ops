resource "aws_cognito_user_pool" "pool" {
  name                     = var.user_pool_name
  auto_verified_attributes = ["email"]
  mfa_configuration        = "ON"

  software_token_mfa_configuration {
    enabled = true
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

  device_configuration {
    challenge_required_on_new_device      = true
    device_only_remembered_on_user_prompt = false
  }

  schema {
    name                     = "email"
    attribute_data_type      = "String"
    developer_only_attribute = false
    mutable                  = true  # false for "sub"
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


resource "aws_cognito_user_pool_domain" "portal-users" {
  lifecycle {
    create_before_destroy = false
  }
  domain       = var.domain
  user_pool_id = aws_cognito_user_pool.pool.id
}