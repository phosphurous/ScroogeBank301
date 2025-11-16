provider "aws" {
  region     = "ap-southeast-1"
  access_key = var.client_service_access_key
  secret_key = var.client_service_secret_key
}