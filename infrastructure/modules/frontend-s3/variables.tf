variable "secret_key" {
  description = "AWS secret key"
  type        = string
  sensitive   = true
}

variable "access_key" {
  description = "AWS access key"
  type        = string
  sensitive   = true
}

# ============================================================================
# REQUIRED VARIABLES
# ============================================================================

variable "bucket_name" {
  description = "Name of the S3 bucket (must be globally unique)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.bucket_name))
    error_message = "Bucket name must be lowercase alphanumeric with hyphens, and cannot start or end with a hyphen."
  }
}

variable "build_path" {
  description = "Path to the frontend build directory (e.g., ./frontend/out or ./frontend/.next)"
  type        = string
  default     = "../frontend/out"
}

variable "api_base_url" {
  description = "Base URL the SPA should call (e.g., http(s)://<alb-host> or custom domain)"
  type        = string
}

# ============================================================================
# CLOUDFRONT VARIABLES
# ============================================================================

variable "cloudfront_price_class" {
  description = "CloudFront price class (PriceClass_All, PriceClass_200, PriceClass_100)"
  type        = string
  default     = "PriceClass_100" # US, Canada, Europe

  validation {
    condition     = contains(["PriceClass_All", "PriceClass_200", "PriceClass_100"], var.cloudfront_price_class)
    error_message = "Must be a valid CloudFront price class."
  }
}

# ============================================================================
# CUSTOM DOMAIN VARIABLES (Optional)
# ============================================================================

variable "use_custom_domain" {
  description = "Whether to use a custom domain name"
  type        = bool
  default     = false
}

variable "domain_names" {
  description = "List of custom domain names (e.g., ['example.com', 'www.example.com'])"
  type        = list(string)
  default     = []
}

variable "acm_certificate_arn" {
  description = "ARN of ACM certificate for custom domain (must be in us-east-1)"
  type        = string
  default     = ""
}

# ============================================================================
# REGION VARIABLE
# ============================================================================

variable "aws_region" {
  description = "AWS region for S3 bucket"
  type        = string
  default     = "us-east-1"
}

# ============================================================================
# ALB VARIABLES
# ============================================================================
# Public DNS name of the ALB
variable "api_alb_dns_name" {
  description = "ALB DNS used by CloudFront to forward /api/*"
  type        = string
}

# CF -> ALB protocol (set true if your ALB has HTTPS listener + ACM cert)
variable "api_alb_use_https" {
  description = "Use HTTPS from CloudFront to ALB origin"
  type        = bool
  default     = false
}

# Recommended: disable caching for /api/*
variable "api_cache_disable" {
  description = "Disable caching on /api/* CloudFront behavior"
  type        = bool
  default     = true
}