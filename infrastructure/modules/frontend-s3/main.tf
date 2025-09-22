# S3 Bucket
resource "aws_s3_bucket" "frontend" {
    bucket = var.bucket_name
    force_destroy = true
}

# S3 Website Configuration
resource "aws_s3_bucket_website_configuration" "frontend" {
  bucket = var.bucket_name

  index_document {
    suffix = "index.html"
  }
}

# S3 ACL Policy
resource "aws_s3_bucket_ownership_controls" "frontend" {
  bucket = aws_s3_bucket.frontend.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_acl" "frontend" {
depends_on = [
    aws_s3_bucket_ownership_controls.frontend,
    aws_s3_bucket_public_access_block.frontend,
  ]

  bucket = aws_s3_bucket.frontend.id
  acl    = "public-read"
}

# Upload React build
resource "aws_s3_object" "frontend_files" {
  for_each = fileset(var.build_path, "**/*")
  bucket   = aws_s3_bucket.frontend.id
  key      = each.value
  source   = "${var.build_path}/${each.value}"
  etag     = filemd5("${var.build_path}/${each.value}")
}
