# Security group
resource "aws_security_group" "chatbot_sg" {
  name        = "chatbot-sg"
  description = "Allow HTTP and SSH"
  vpc_id      = var.vpc_id  # default VPC

  ingress {
    description = "Allow HTTP traffic from ALB"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    security_groups = [var.alb_sg_id]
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

resource "aws_instance" "this_az1" {
  ami           = var.ami
  instance_type = var.instance_type
  key_name      = "chatbot-key"

  iam_instance_profile = aws_iam_instance_profile.chatbot_ec2_profile.name
  vpc_security_group_ids = [aws_security_group.chatbot_sg.id]
  subnet_id              = var.subnet_az1

  associate_public_ip_address = false
  user_data = <<-EOF
                #!/bin/bash
                # Update and install Docker
                dnf update -y
                dnf install -y docker
                systemctl enable docker
                systemctl start docker
                usermod -aG docker ec2-user

                aws s3 cp s3://chatbot-service-environment-variables/.env /home/ec2-user/.env
                echo "FRONTEND_ORIGIN=${var.frontend_domain}" >> /home/ec2-user/.env
                echo "CLIENT_SERVICE=${var.client_service_domain}" >> /home/ec2-user/.env
                source /home/ec2-user/.env
                echo "$GITHUB_PAT" | docker login ghcr.io -u "$GITHUB_USER" --password-stdin
                # Pull your Docker image
                docker pull ghcr.io/cs301-itsa/g4t2-chatbot-service:latest

                # Run the container
                docker run -d --name chatbot-service -p 8080:8000 \
                -e GEMINI_API_KEY="$GEMINI_API_KEY" \
                -e CLIENT_SERVICE="$CLIENT_SERVICE" \
                -e FRONTEND_ORIGIN="$FRONTEND_ORIGIN" \
                ghcr.io/cs301-itsa/g4t2-chatbot-service:latest
                EOF
  tags = var.tags
}

resource "aws_instance" "this_az2" {
  ami           = var.ami
  instance_type = var.instance_type
  key_name      = "chatbot-key"

  iam_instance_profile = aws_iam_instance_profile.chatbot_ec2_profile.name
  vpc_security_group_ids = [aws_security_group.chatbot_sg.id]
  subnet_id              = var.subnet_az2

  associate_public_ip_address = false
  user_data = <<-EOF
                #!/bin/bash
                # Update and install Docker
                dnf update -y
                dnf install -y docker
                systemctl enable docker
                systemctl start docker
                usermod -aG docker ec2-user

                aws s3 cp s3://chatbot-service-environment-variables/.env /home/ec2-user/.env
                echo "FRONTEND_ORIGIN=${var.frontend_domain}" >> /home/ec2-user/.env
                echo "CLIENT_SERVICE=${var.client_service_domain}" >> /home/ec2-user/.env
                source /home/ec2-user/.env
                echo "$GITHUB_PAT" | docker login ghcr.io -u "$GITHUB_USER" --password-stdin
                # Pull your Docker image
                docker pull ghcr.io/cs301-itsa/g4t2-chatbot-service:latest

                # Run the container
                docker run -d --name chatbot-service -p 8080:8000 \
                -e GEMINI_API_KEY="$GEMINI_API_KEY" \
                -e CLIENT_SERVICE="$CLIENT_SERVICE" \
                -e FRONTEND_ORIGIN="$FRONTEND_ORIGIN" \
                ghcr.io/cs301-itsa/g4t2-chatbot-service:latest
                EOF
  tags = var.tags
}

resource "aws_lb_target_group_attachment" "attach_az1" {
  target_group_arn = var.target_group_arn
  target_id        = aws_instance.this_az1.id
  port             = 8080 # <-- Must match the Target Group port
}

resource "aws_lb_target_group_attachment" "attach_az2" {
  target_group_arn = var.target_group_arn
  target_id        = aws_instance.this_az2.id
  port             = 8080 # <-- Must match the Target Group port
}