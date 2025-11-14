provider "aws" {
  access_key                  = var.frontend_access_key
  secret_key                  = var.frontend_secret_key
  region                      = var.aws_region
  s3_use_path_style           = false
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  # endpoints {
  #   apigateway      = "http://localhost:4566"
  #   apigatewayv2    = "http://localhost:4566"
  #   autoscaling     = "http://localhost:4566"
  #   cloudformation  = "http://localhost:4566"
  #   cloudfront      = "http://localhost:4566"
  #   cloudwatch      = "http://localhost:4566"
  #   cognitoidentity = "http://localhost:4566"
  #   cognitoidp      = "http://localhost:4566"
  #   dynamodb        = "http://localhost:4566"
  #   ec2             = "http://localhost:4566"
  #   elbv2           = "http://localhost:4566"
  #   es              = "http://localhost:4566"
  #   elasticache     = "http://localhost:4566"
  #   events          = "http://localhost:4566"
  #   iam             = "http://localhost:4566"
  #   lambda          = "http://localhost:4566"
  #   rds             = "http://localhost:4566"
  #   route53         = "http://localhost:4566"
  #   s3              = "http://s3.localhost.localstack.cloud:4566"
  #   secretsmanager  = "http://localhost:4566"
  #   ses             = "http://localhost:4566"
  #   sesv2           = "http://localhost:4566"
  #   sns             = "http://localhost:4566"
  #   sqs             = "http://localhost:4566"
  #   ssm             = "http://localhost:4566"
  #   stepfunctions   = "http://localhost:4566"
  #   sts             = "http://localhost:4566"
  # }
}

# ============================================================================
# S3 BUCKET
# ============================================================================

resource "aws_s3_bucket" "frontend" {
  bucket        = var.bucket_name
  force_destroy = true
}

# ============================================================================
# S3 BUCKET VERSIONING (Optional but recommended)
# ============================================================================

resource "aws_s3_bucket_versioning" "frontend" {
  bucket = aws_s3_bucket.frontend.id
  versioning_configuration {
    status = "Enabled"
  }
  depends_on = [aws_s3_bucket.frontend]
}

# ============================================================================
# S3 BUCKET OWNERSHIP CONTROLS (For ACL)
# ============================================================================

resource "aws_s3_bucket_ownership_controls" "frontend" {
  bucket = aws_s3_bucket.frontend.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
  depends_on = [aws_s3_bucket.frontend]
}

# ============================================================================
# S3 BUCKET ACL - Private (Only CloudFront can access)
# ============================================================================

resource "aws_s3_bucket_acl" "frontend" {
  depends_on = [
    aws_s3_bucket.frontend,
    aws_s3_bucket_ownership_controls.frontend
  ]

  bucket = aws_s3_bucket.frontend.id
  acl    = "private"
}

# ============================================================================
# S3 BUCKET PUBLIC ACCESS BLOCK (Security best practice)
# ============================================================================

resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
  depends_on = [aws_s3_bucket.frontend]
}

# ============================================================================
# CLOUDFRONT ORIGIN ACCESS CONTROL (OAC) - Modern approach
# ============================================================================

resource "aws_cloudfront_origin_access_control" "frontend" {
  name                              = "${var.bucket_name}-${var.environment}-oac"
  description                       = "OAC for ${var.bucket_name}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# ============================================================================
# S3 BUCKET POLICY - Allow CloudFront access via OAC
# ============================================================================

resource "aws_s3_bucket_policy" "frontend" {
  bucket = aws_s3_bucket.frontend.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.frontend.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.frontend.arn
          }
        }
      }
    ]
  })
  depends_on = [
    aws_s3_bucket.frontend,
    aws_cloudfront_distribution.frontend,
    aws_s3_bucket_public_access_block.frontend
  ]
}

# ============================================================================
# CLOUDFRONT DISTRIBUTION
# ============================================================================

resource "aws_cloudfront_distribution" "frontend" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CloudFront distribution for ${var.bucket_name}"
  default_root_object = "index.html"
  price_class         = var.cloudfront_price_class

  # Aliases (custom domain names)
  aliases = var.domain_names

  # S3 Origin
  origin {
    domain_name              = aws_s3_bucket.frontend.bucket_regional_domain_name
    origin_id                = "S3-${var.bucket_name}"
    origin_access_control_id = aws_cloudfront_origin_access_control.frontend.id
  }

  # Default Cache Behavior
  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${var.bucket_name}"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
    compress               = true
  }

  # Custom Error Responses (for SPA routing)
  custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 300
  }

  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 300
  }

  # Restrictions
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # SSL Certificate
  viewer_certificate {
    cloudfront_default_certificate = var.use_custom_domain ? false : true
    acm_certificate_arn            = var.use_custom_domain ? var.acm_certificate_arn : null
    ssl_support_method             = var.use_custom_domain ? "sni-only" : null
    minimum_protocol_version       = "TLSv1.2_2021"
  }

  depends_on = [
    aws_s3_bucket.frontend,
    aws_cloudfront_origin_access_control.frontend
  ]
}

# ============================================================================
# BUILD FRONTEND WITH ALB URL
# ============================================================================

resource "null_resource" "build_frontend" {
  # Rebuild when ALB DNS changes or frontend code changes
  triggers = {
    alb_dns_name     = var.alb_dns_name
    package_json     = filemd5("${var.frontend_source_path}/package.json")
    package_lock     = fileexists("${var.frontend_source_path}/package-lock.json") ? filemd5("${var.frontend_source_path}/package-lock.json") : ""
    # Add trigger for source code changes (optional, can be expensive for large projects)
    # src_hash = sha256(join("", [for f in fileset("${var.frontend_source_path}/src", "**/*") : filemd5("${var.frontend_source_path}/src/${f}")]))
  }

  provisioner "local-exec" {
    command = <<-EOF
      cd ${var.frontend_source_path}
      echo "Installing dependencies..."
      npm ci
      echo "Building frontend with API_URL=http://${var.alb_dns_name}"
      export VITE_CLIENT_SERVICE=http://${var.alb_dns_name}/api/client
      export VITE_CHATBOT_SERVICE=http://${var.alb_dns_name}/api/chatbot
      export VITE_USER_SERVICE=http://${var.alb_dns_name}/api/users
      export VITE_TRANSACTIONS_SERVICE=http://${var.alb_dns_name}/api/transactions
      npm run build
      echo "Frontend build complete!"
    EOF
    
    # Use bash for better compatibility
    # interpreter = ["/bin/bash", "-c"]
  }
}

# ============================================================================
# UPLOAD FRONTEND BUILD TO S3
# ============================================================================

resource "aws_s3_object" "frontend" {
  for_each = fileset(var.build_path, "**/*")

  bucket = aws_s3_bucket.frontend.id
  key    = each.value
  source = "${var.build_path}/${each.value}"
  etag   = filemd5("${var.build_path}/${each.value}")

  # Set content type based on file extension
  content_type = lookup(
    {
      "html"  = "text/html"
      "css"   = "text/css"
      "js"    = "application/javascript"
      "json"  = "application/json"
      "png"   = "image/png"
      "jpg"   = "image/jpeg"
      "jpeg"  = "image/jpeg"
      "gif"   = "image/gif"
      "svg"   = "image/svg+xml"
      "ico"   = "image/x-icon"
      "woff"  = "font/woff"
      "woff2" = "font/woff2"
      "ttf"   = "font/ttf"
    },
    split(".", each.value)[length(split(".", each.value)) - 1],
    "application/octet-stream"
  )

  # Cache control headers
  cache_control = lookup(
    {
      "html"  = "no-cache, no-store, must-revalidate"
      "css"   = "max-age=31536000, immutable"
      "js"    = "max-age=31536000, immutable"
      "png"   = "max-age=31536000, immutable"
      "jpg"   = "max-age=31536000, immutable"
      "jpeg"  = "max-age=31536000, immutable"
      "svg"   = "max-age=31536000, immutable"
      "ico"   = "max-age=31536000, immutable"
      "woff"  = "max-age=31536000, immutable"
      "woff2" = "max-age=31536000, immutable"
    },
    split(".", each.value)[length(split(".", each.value)) - 1],
    "max-age=3600"
  )

   depends_on = [
    null_resource.build_frontend,
    aws_s3_bucket.frontend,
    aws_s3_bucket_ownership_controls.frontend,
    aws_s3_bucket_acl.frontend,
    aws_s3_bucket_public_access_block.frontend
  ]
}

# ============================================================================
# CLOUDFRONT CACHE INVALIDATION (Optional - for CI/CD)
# ============================================================================

# resource "null_resource" "cloudfront_invalidation" {
#   depends_on = [aws_s3_object.frontend]

#   triggers = {
#     build_hash = sha256(join("", [for f in fileset(var.build_path, "**/*") : filemd5("${var.build_path}/${f}")]))
#   }

#   provisioner "local-exec" {
#     command = "aws cloudfront create-invalidation --distribution-id ${aws_cloudfront_distribution.frontend.id} --paths '/*'"
#   }
# }
