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
}

resource "aws_cognito_user_group" "admin_group" {
  name         = "admin"
  user_pool_id = aws_cognito_user_pool.user_pool.id
  description  = "Administrators group"
  precedence   = 1
}

resource "aws_cognito_user_group" "user_group" {
  name         = "user"
  user_pool_id = aws_cognito_user_pool.user_pool.id
  description  = "Standard users group"
  precedence   = 2
}

resource "null_resource" "seed_root_user" {
  provisioner "local-exec" {
    command = <<EOT
aws cognito-idp admin-create-user \
  --region us-east-1 \
  --endpoint-url=http://localhost:4566 \
  --user-pool-id ${aws_cognito_user_pool.user_pool.id} \
  --username root@example.com \
  --user-attributes Name=email,Value=root@example.com Name=email_verified,Value=true \
  --temporary-password RootTemp123! &&

aws cognito-idp admin-set-user-password \
  --region us-east-1 \
  --endpoint-url=http://localhost:4566 \
  --user-pool-id ${aws_cognito_user_pool.user_pool.id} \
  --username root@example.com \
  --password RootTemp123! \
  --permanent &&

aws cognito-idp admin-add-user-to-group \
  --region us-east-1 \
  --endpoint-url=http://localhost:4566 \
  --user-pool-id ${aws_cognito_user_pool.user_pool.id} \
  --username root@example.com \
  --group-name admin
EOT
  }

  depends_on = [
    aws_cognito_user_group.admin_group
  ]
}