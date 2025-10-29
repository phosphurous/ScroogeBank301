variable "vpc_name" {
  description = "name of vpc"
  type        = string
}

variable "vpc_id" {
  description = "id of vpc"
  type        = string
}

variable "public_subnets" {
  description = "id of public_subnets"
  type        = list(string)
}
variable "private_subnets" {
  description = "id of private_subnets"
  type        = list(string)
}

variable "common_tags" {
  description = "Common tags inherited from the root module"
  type        = map(string)
}