variable "ami_id" {
  description = "AMI ID for the logging service EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the logging service"
  type        = string
  default     = "t3.micro"
}

variable "queue_arn" {
  description = "ARN of the SQS queue the logging service will consume from"
  type        = string
}

variable "user_data" {
  description = "Optional user data script to configure the logging service instance"
  type        = string
  default     = ""
}