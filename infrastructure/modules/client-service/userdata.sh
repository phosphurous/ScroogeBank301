#!/bin/bash
set -e

# Install Docker & AWS CLI
apt-get update -y
apt-get install -y ca-certificates curl awscli docker.io dos2unix

systemctl enable docker
systemctl start docker
usermod -aG docker ubuntu || true

# Fetch .env from S3 (uses instance role credentials)
aws s3 cp s3://client-service-environment-variables/.env /home/ubuntu/.env
chown ubuntu:ubuntu /home/ubuntu/.env
dos2unix /home/ubuntu/.env

# Load env vars (GITHUB_USER, GITHUB_PAT)
set -a
source /home/ubuntu/.env
set +a

# Login to GHCR
echo "$GITHUB_PAT" | docker login ghcr.io -u "$GITHUB_USER" --password-stdin

# Pull image
docker pull ghcr.io/cs301-itsa/g4t2-clients-service:latest

# Ensure idempotency
docker rm -f clients-service || true

# Run container
docker run -d --name clients-service -p 8080:8080 \
    -e DB_URL=jdbc:postgresql://${aws_db_instance}:5432/clientdb \
    -e DB_USER="$DB_USER" \
    -e DB_PASS="$DB_PASS" \
    ghcr.io/cs301-itsa/g4t2-clients-service:latest

echo "Client service container started" > /var/log/client-service-init.log