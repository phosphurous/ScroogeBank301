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