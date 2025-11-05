region                = "ap-southeast-1"

vpc_cidr_block        = "10.0.0.0/16"

# Public subnets
public_subnet1_cidr   = "10.0.1.0/24"
public_subnet2_cidr   = "10.0.2.0/24"

# Private subnets
private_subnet1_cidr  = "10.0.101.0/24"
private_subnet2_cidr  = "10.0.102.0/24"

availability_zone1    = "ap-southeast-1a"
availability_zone2    = "ap-southeast-1b"
vpc_name              = "production-vpc"

# local or production
environment           = "local"
base_tag              = "G4T2"

# user_container_image  = "864981721412.dkr.ecr.ap-southeast-1.amazonaws.com/user-service:latest-v8"
# product_container_image  = "864981721412.dkr.ecr.ap-southeast-1.amazonaws.com/product-service:latest-v7"
# transaction_container_image  = "864981721412.dkr.ecr.ap-southeast-1.amazonaws.com/product-service:latest-v7"

# SES configuration for email sending
ses_email  = "1nnumitestX@gmail.com"   # replace with your Gmail to verify in SES
ses_domain = ""                          # leave empty since you can't verify gmail.com domain

