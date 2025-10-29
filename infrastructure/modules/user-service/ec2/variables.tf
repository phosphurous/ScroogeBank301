variable "service_tags" {
  description = "resource common tags"
  type        = map(string)
}

variable "ami" {
  description = "amazon resource image"
  type        = string
}

variable "instance_type" {
  description = "instance type"
  type        = string
}
variable "subnet_az1" {
  description = "availablility zone 1 subnet id"
  type        = string
}
variable "subnet_az2" {
  description = "availability zone 2 subnet id"
  type        = string
}

variable "max_size" {
    description = "maximum number of instances allowed in ASG"
    type        = number
}