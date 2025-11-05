#!/bin/bash

frontend_domain="${frontend_domain}"
cognito_client_id="${cognito_client_id}"
user_pool_id="${user_pool_id}"

dnf update -y
dnf install -y docker
systemctl enable docker
systemctl start docker
usermod -aG docker ec2-user

aws s3 cp s3://g4t2-user-service/.env /home/ec2-user/.env
echo "PRODUCTION_FE_DOMAIN=$frontend_domain" >> /home/ec2-user/.env
echo "AWS_COGNITO_USER_POOL_CLIENT_ID=$cognito_client_id" >> /home/ec2-user/.env
echo "AWS_COGNITO_USER_POOL_ID=$user_pool_id" >> /home/ec2-user/.env
source /home/ec2-user/.env
echo "$GITHUB_PAT" | docker login ghcr.io -u "$GITHUB_USER" --password-stdin
# Pull your Docker image
docker pull ghcr.io/cs301-itsa/g4t2-users-service:latest

# Run the container
docker run -d --name users-service -p 8080:8080 \
--env-file /home/ec2-user/.env \
ghcr.io/cs301-itsa/g4t2-users-service:latest
