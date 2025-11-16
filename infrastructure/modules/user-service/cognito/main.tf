resource "aws_cognito_user_pool" "user_pool" {
  tags = var.service_tags
  name = "user-pool"

  email_verification_subject = "Your verification code"
  email_verification_message = "Your verification code is {####}."
  auto_verified_attributes   = ["email"]
  mfa_configuration          = var.environment == "production" ? "ON" : "OFF"
  dynamic "software_token_mfa_configuration" {
    for_each = var.environment == "production" ? [1] : []
    content {
      enabled = true
    }
  }

  email_configuration {
    email_sending_account = "COGNITO_DEFAULT"
  }
  username_attributes = ["email"]

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  # schema {
  #   name = "custom:field"      # for custom attribute, prefix with "custom:"
  #   attribute_data_type = "String"  # or Number, Boolean, DateTime
  #   mutable = true                  # can user update after creation?
  #   required = false                # is this attribute required during signup?
  #   string_attribute_constraints {
  #     min_length = 0
  #     max_length = 50
  #   }
  # }

  password_policy {
    minimum_length    = 6
    require_uppercase = false
    require_lowercase = false
    require_numbers   = false
    require_symbols   = false
  }

  # MFA
  device_configuration {
    challenge_required_on_new_device      = true
    device_only_remembered_on_user_prompt = false
  }
}

resource "aws_cognito_user_pool_client" "user_pool_client" {
  name         = "user_pool_client"
  user_pool_id = aws_cognito_user_pool.user_pool.id

  generate_secret = false

  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_ADMIN_USER_PASSWORD_AUTH"
  ]

  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["openid", "email", "profile"]
  allowed_oauth_flows_user_pool_client = true
  callback_urls                        = ["${var.frontend_domain}/auth/callback", "http://localhost:5173/auth/callback", "https://example.com"]
  logout_urls                          = ["${var.frontend_domain}/auth/logout", "http://localhost:5173/auth/logout", "https://example.com"]
  supported_identity_providers         = ["COGNITO"]
}
resource "aws_cognito_user_pool_domain" "domain" {
  domain       = "scrooge-bank-${var.environment}"
  user_pool_id = aws_cognito_user_pool.user_pool.id
}

resource "aws_cognito_user_group" "superadmin_group" {
  name         = "superadmin"
  user_pool_id = aws_cognito_user_pool.user_pool.id
  description  = "Superadmin group"
  precedence   = 1
}
resource "aws_cognito_user_group" "admin_group" {
  name         = "admin"
  user_pool_id = aws_cognito_user_pool.user_pool.id
  description  = "Administrators group"
  precedence   = 2
}

resource "aws_cognito_user_group" "user_group" {
  name         = "agent"
  user_pool_id = aws_cognito_user_pool.user_pool.id
  description  = "Standard agents group"
  precedence   = 3
}

resource "aws_cognito_user" "superadmin" {
  user_pool_id = aws_cognito_user_pool.user_pool.id
  username     = var.admin_email
  attributes = {
    email = var.admin_email
    # email_verified = "true"
  }
  temporary_password   = var.admin_default_password
  force_alias_creation = false

  depends_on = [
    aws_cognito_user_group.superadmin_group
  ]
}
resource "aws_cognito_user_in_group" "superadmin_assignment" {
  user_pool_id = aws_cognito_user_pool.user_pool.id
  username     = aws_cognito_user.superadmin.username
  group_name   = aws_cognito_user_group.superadmin_group.name

  depends_on = [
    aws_cognito_user_group.superadmin_group,
    aws_cognito_user.superadmin
  ]
}


# resource "aws_cognito_user_pool_ui_customization" "ui" {
#   css        = ".label-customizable {font-weight: 400;}"
#   image_file = filebase64("static/icons8-bank-48.png")

#   # Refer to the aws_cognito_user_pool_domain resource's
#   # user_pool_id attribute to ensure it is in an 'Active' state
#   user_pool_id = aws_cognito_user_pool_domain.domain.user_pool_id
# }