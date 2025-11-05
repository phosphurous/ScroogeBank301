terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }

  required_version = ">= 1.2.0"
}

provider "aws" {
  region  = "ap-southeast-1"
}

module "chatbot-service" {
  source        = "../modules/chatbot-service"
  ami           = "ami-0609186b60570e9c9"
  instance_type = "t3.micro"
}