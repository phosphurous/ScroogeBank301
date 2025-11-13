variable "frontend_secret_key" {
  description = "AWS secret key"
  type        = string
  sensitive   = true
}

variable "frontend_access_key" {
  description = "AWS access key"
  type        = string
  sensitive   = true
}

# ============================================================================
# BUCKET VARIABLES
# ============================================================================

variable "bucket_name" {
  description = "Name of the S3 bucket (must be globally unique)"
  type        = string
  default     = "g4t2-frontend-bucket"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.bucket_name))
    error_message = "Bucket name must be lowercase alphanumeric with hyphens, and cannot start or end with a hyphen."
  }
}

# ============================================================================
# BUILD FRONTEND VARIABLES
# ============================================================================

variable "build_path" {
  description = "Path to the frontend build directory (e.g., ./frontend/out or ./frontend/.next)"
  type        = string
  default = "../../../frontend/dist"
}

variable "frontend_source_path" {
  description = "Path to the frontend source code directory"
  type        = string
  default = "../../../frontend"
}

variable "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  type        = string
}

variable "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  type        = string
}

variable "frontend_source_path" {
  description = "Path to the frontend source code directory"
  type        = string
  default     = "../../frontend"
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

variable "environment" {
  description = "Deployment environment (e.g., local, dev, prod) used to suffix names to avoid collisions"
  type        = string
  default     = "local"
}

