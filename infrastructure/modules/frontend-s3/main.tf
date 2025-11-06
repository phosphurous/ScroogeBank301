provider "aws" {
  region = "ap-southeast-1"
}

provider "aws" {
  access_key                  = var.access_key
  secret_key                  = var.secret_key
  region                      = var.aws_region
  s3_use_path_style           = false
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    apigateway      = "http://localhost:4566"
    apigatewayv2    = "http://localhost:4566"
    autoscaling     = "http://localhost:4566"
    cloudformation  = "http://localhost:4566"
    cloudfront      = "http://localhost:4566"
    cloudwatch      = "http://localhost:4566"
    cognitoidentity = "http://localhost:4566"
    cognitoidp      = "http://localhost:4566"
    dynamodb        = "http://localhost:4566"
    ec2             = "http://localhost:4566"
    elbv2           = "http://localhost:4566"
    es              = "http://localhost:4566"
    elasticache     = "http://localhost:4566"
    events          = "http://localhost:4566"
    iam             = "http://localhost:4566"
    lambda          = "http://localhost:4566"
    rds             = "http://localhost:4566"
    route53         = "http://localhost:4566"
    s3              = "http://s3.localhost.localstack.cloud:4566"
    secretsmanager  = "http://localhost:4566"
    ses             = "http://localhost:4566"
    sesv2           = "http://localhost:4566"
    sns             = "http://localhost:4566"
    sqs             = "http://localhost:4566"
    ssm             = "http://localhost:4566"
    stepfunctions   = "http://localhost:4566"
    sts             = "http://localhost:4566"
  }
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
}

# ============================================================================
# S3 BUCKET OWNERSHIP CONTROLS (For ACL)
# ============================================================================

resource "aws_s3_bucket_ownership_controls" "frontend" {
  bucket = aws_s3_bucket.frontend.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# ============================================================================
# S3 BUCKET ACL - Private (Only CloudFront can access)
# ============================================================================

resource "aws_s3_bucket_acl" "frontend" {
  depends_on = [aws_s3_bucket_ownership_controls.frontend]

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
}

# ============================================================================
# CLOUDFRONT ORIGIN ACCESS CONTROL (OAC) - Modern approach
# ============================================================================

resource "aws_cloudfront_origin_access_control" "frontend" {
  name                              = "${var.bucket_name}-oac"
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
        Sid    = "AllowCloudFrontServiceReadViaOAC"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.frontend.arn}/*"
        Condition = {
          StringEquals = {
#            "AWS:SourceArn" = aws_cloudfront_distribution.frontend.arn
            "s3:authType" = "REST-HEADER"
          }
        }
      }
    ]
  })
}

resource "aws_cloudfront_cache_policy" "api_no_cache" {
  name        = "${var.bucket_name}-api-no-cache"
  default_ttl = var.api_cache_disable ? 0 : 1
  max_ttl     = var.api_cache_disable ? 1 : 60
  min_ttl     = 0

  parameters_in_cache_key_and_forwarded_to_origin {
    enable_accept_encoding_brotli = true
    enable_accept_encoding_gzip   = true
    headers_config         { header_behavior = "none" }
    cookies_config         { cookie_behavior = "all" }
    query_strings_config   { query_string_behavior = "all" }
  }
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

  # ALB Origin
  origin {
    domain_name = var.api_alb_dns_name
    origin_id = "alb-api"
    custom_origin_config {
      http_port = 80
      https_port = 443
      origin_protocol_policy = var.api_alb_use_https ? "https-only" : "http-only"
      origin_ssl_protocols = ["TLSv1.2"]
    }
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

  # Ordered Cache Behavior
  ordered_cache_behavior {
    path_pattern = "/api/*"
    target_origin_id = "alb-api"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods        = ["GET","HEAD","OPTIONS","PUT","POST","PATCH","DELETE"]
    cached_methods         = ["GET","HEAD","OPTIONS"]

    cache_policy_id          = aws_cloudfront_cache_policy.api_no_cache.id
    compress                 = true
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
}

# Runtime config consumed by the SPA at /config.json
resource "aws_s3_object" "runtime_config" {
  bucket       = aws_s3_bucket.frontend.id
  key          = "config.json"
  content_type = "application/json"
  content = jsonencode({
    API_BASE           = var.api_base_url
    USERS_PATH         = "/api/users"
    TRANSACTIONS_PATH  = "/api/transactions"
    CLIENTS_PATH       = "/api/clients"
    CHATBOT_PATH       = "/api/chatbot"
  })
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
