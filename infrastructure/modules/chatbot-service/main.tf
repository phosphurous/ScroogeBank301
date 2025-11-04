data "aws_vpc" "default" {
  default = true
}

# Security group allowing HTTP (80) and SSH (22)
resource "aws_security_group" "chatbot_sg" {
  name        = "chatbot-sg"
  description = "Allow HTTP and SSH"
  vpc_id      = data.aws_vpc.default.id  # default VPC

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow SSH from your IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_instance_profile" "chatbot_ec2_profile" {
  name = "ChatbotEC2InstanceProfile"
  role = "ChatbotServiceEC2S3ReadRole"
}

resource "aws_instance" "this" {
  ami           = var.ami
  instance_type = var.instance_type
  key_name      = "chatbot-key" 
  iam_instance_profile = aws_iam_instance_profile.chatbot_ec2_profile.name
  vpc_security_group_ids = [aws_security_group.chatbot_sg.id]

  user_data = <<-EOF
                #!/bin/bash
                # Update and install Docker
                dnf update -y
                dnf install -y docker
                systemctl enable docker
                systemctl start docker
                usermod -aG docker ec2-user

                aws s3 cp s3://chatbot-service-environment-variables/.env /home/ec2-user/.env
                source /home/ec2-user/.env
                echo "$GITHUB_PAT" | docker login ghcr.io -u "$GITHUB_USER" --password-stdin
                # Pull your Docker image
                docker pull ghcr.io/cs301-itsa/g4t2-chatbot-service:latest

                # Run the container
                docker run -d --name chatbot-service -p 80:8000 \
                -e GEMINI_API_KEY="$GEMINI_API_KEY" \
                -e CLIENT_SERVICE="$CLIENT_SERVICE" \
                -e FRONTEND_ORIGIN="$FRONTEND_ORIGIN" \
                ghcr.io/cs301-itsa/g4t2-chatbot-service:latest
                EOF
}

# Output the public IP
output "chatbot_public_ip" {
  value = aws_instance.this.public_ip
}