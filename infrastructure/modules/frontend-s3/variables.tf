variable "bucket_name" {
  description = "S3 bucket name for the frontend"
  type        = string
}

variable "build_path" {
  description = "Local path to the React build folder"
  type        = string
}
