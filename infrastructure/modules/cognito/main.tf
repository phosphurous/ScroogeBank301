resource "aws_cognito_user_pool" "user_pool" {
  name = "user-pool"

  auto_verified_attributes = ["email"]
  username_attributes      = ["email"]

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  password_policy {
    minimum_length    = 6
    require_uppercase = false
    require_lowercase = false
    require_numbers   = false
    require_symbols   = false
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

  allowed_oauth_flows        = ["code"]
  allowed_oauth_scopes       = ["openid", "email", "profile"]
  allowed_oauth_flows_user_pool_client = true
  callback_urls              = ["http://localhost:8080/api/users/auth/callback"]
  logout_urls                = ["http://localhost:8080/api/users/logout"]
  supported_identity_providers = ["COGNITO"]
}

resource "aws_cognito_user_pool_domain" "domain" {
  domain       = "app-domain"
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
  username     = "superadmin@example.com"
  attributes = {
    email          = "superadmin@example.com"
    email_verified = "true"
  }
  temporary_password = "TempPassw0rd!"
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


output "cognito_client_id" {
  value = aws_cognito_user_pool_client.user_pool_client.id
}
output "user_pool_id" {
  value = aws_cognito_user_pool.user_pool.id
}