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

# Inject SQS / SES values produced by Terraform into the .env so the container can pick them up.
# These template variables are provided by Terraform when rendering this userdata script:
#   ${sqs_queue_url} and ${ses_sender_email}
if [ -n "${sqs_queue_url}" ]; then
  if grep -q '^SQS_QUEUE_URL=' /home/ubuntu/.env 2>/dev/null; then
    sed -i "s|^SQS_QUEUE_URL=.*|SQS_QUEUE_URL=${sqs_queue_url}|" /home/ubuntu/.env
  else
    echo "SQS_QUEUE_URL=${sqs_queue_url}" >> /home/ubuntu/.env
  fi
fi

if [ -n "${ses_sender_email}" ]; then
  if grep -q '^SES_SENDER_EMAIL=' /home/ubuntu/.env 2>/dev/null; then
    sed -i "s|^SES_SENDER_EMAIL=.*|SES_SENDER_EMAIL=${ses_sender_email}|" /home/ubuntu/.env
  else
    echo "SES_SENDER_EMAIL=${ses_sender_email}" >> /home/ubuntu/.env
  fi
  # Ensure default recipient fallback mirrors sender when not otherwise supplied
  if ! grep -q '^SES_TO_EMAIL=' /home/ubuntu/.env 2>/dev/null; then
    echo "SES_TO_EMAIL=${ses_sender_email}" >> /home/ubuntu/.env
  fi
fi

# Always persist AWS region into the environment file for the Spring app
if [ -n "${AWS_REGION}" ]; then
  if grep -q '^AWS_REGION=' /home/ubuntu/.env 2>/dev/null; then
    sed -i "s|^AWS_REGION=.*|AWS_REGION=${AWS_REGION}|" /home/ubuntu/.env
  else
    echo "AWS_REGION=${AWS_REGION}" >> /home/ubuntu/.env
  fi
fi

# Load env vars (GITHUB_USER, GITHUB_PAT and injected SQS/SES vars)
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
  -e DB_USER=${DB_USER} \
  -e DB_PASS=${DB_PASS} \
  -e SQS_QUEUE_URL=${SQS_QUEUE_URL} \
  -e SES_SENDER_EMAIL=${SES_SENDER_EMAIL} \
  -e AWS_REGION=${AWS_REGION} \
  -e API_GATEWAY_ENDPOINT=${API_GATEWAY_ENDPOINT} \
  -e AWS_ACCESS_KEY_ID=${AWS_ACCESS_KEY_ID} \
  -e AWS_SECRET_ACCESS_KEY=${AWS_SECRET_ACCESS_KEY} \
  ghcr.io/cs301-itsa/g4t2-clients-service:latest

######################################
# Install CloudWatch Agent
######################################
CW_DEB_URL="https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb"
curl -o /tmp/amazon-cloudwatch-agent.deb "$CW_DEB_URL"
dpkg -i /tmp/amazon-cloudwatch-agent.deb || apt-get install -f -y


######################################
# Copy CloudWatch Config (from Terraform-rendered file)
######################################
mkdir -p /opt/aws/amazon-cloudwatch-agent/etc
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json <<EOF
${cloudwatch_agent_config}
EOF


######################################
# Start CloudWatch Agent
######################################
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a stop || true

/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a start \
  -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
  -s

echo "Client service container started" > /var/log/client-service-init.log