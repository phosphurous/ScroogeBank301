variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "client_service_access_key" {
  description = "AWS access key for client service"
  type = string
  sensitive = true
}

variable "client_service_secret_key" {
  description = "AWS secrets key for client service"
  type = string
  sensitive = true
}