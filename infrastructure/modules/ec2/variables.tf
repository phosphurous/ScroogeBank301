# variable "name" {
#   description = "Name of the ec2 instance"
#   type        = string
# }

# variable "subnet_id" {
#   description = "subnet to deploy ec2 instance in"
#   type        = string
# }

# variable "instance_type" {
#   description = "instance type of ec2"
#   type        = string
# }

# variable "ami_id" {
#   description = "ami image to use"
#   type        = string
# }

variable "instances" {
 description = "Map of EC2 instances to create with their configurations"
 type = map(object({
   instance_type = string
   subnet_id     = string
   ami_id        = string
   tags          = map(string)
 }))
}

variable "github_user" {
  description = "GitHub username for GHCR"
  type        = string
}

variable "github_pat" {
  description = "GitHub personal access token"
  type        = string
  sensitive   = true
}

variable "ghcr_owner" {
  description = "Owner/org of GHCR image"
  type        = string
}

variable "ghcr_image" {
  description = "Image name in GHCR"
  type        = string
}

variable "ghcr_tag" {
  description = "Image tag"
  type        = string
  default     = "latest"
}