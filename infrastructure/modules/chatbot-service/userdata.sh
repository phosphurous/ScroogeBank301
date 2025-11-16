#!/bin/bash
dnf update -y
dnf install -y docker
systemctl enable docker
systemctl start docker
usermod -aG docker ec2-user

# Download the base .env file
aws s3 cp s3://chatbot-service-environment-variables/.env /home/ec2-user/.env

# Append additional variables
echo "FRONTEND_ORIGIN=${frontend_domain}" >> /home/ec2-user/.env
echo "BACKEND_SERVICE=${backend_service_domain}" >> /home/ec2-user/.env

# Log in to Docker
source /home/ec2-user/.env
echo "$GITHUB_PAT" | docker login ghcr.io -u "$GITHUB_USER" --password-stdin

# Pull the image
docker pull ghcr.io/cs301-itsa/g4t2-chatbot-service:latest

docker run -d --name chatbot-service -p 8080:8000 \
    --env-file /home/ec2-user/.env \
    ghcr.io/cs301-itsa/g4t2-chatbot-service:latest