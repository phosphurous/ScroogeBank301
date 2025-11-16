# create an outbound connection so NAT GATEWAY can access AWS SERVICES
# -------------------------------
# PUBLIC FACING
# -------------------------------
# Create IGW
resource "aws_internet_gateway" "this" {
  vpc_id = var.vpc_id
  tags = {
    Name = "${var.vpc_name}-igw"
  }
}
# Create RT to use IGW
resource "aws_route_table" "public" {
  vpc_id = var.vpc_id
}
resource "aws_route" "internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}
# public RT should tag to public subnets
resource "aws_route_table_association" "public_assoc_1" {
  subnet_id      = var.public_subnets[0]
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_assoc_2" {
  subnet_id      = var.public_subnets[1]
  route_table_id = aws_route_table.public.id
}

# place nat in the public subnet
resource "aws_eip" "nat_a" {}

resource "aws_eip" "nat_b" {}
# CREATE NAT GATEWAY so that private resources can access AWS SERVICES thru NAT
resource "aws_nat_gateway" "nat_a" {
  allocation_id = aws_eip.nat_a.id
  subnet_id     = var.public_subnets[0]
  depends_on    = [aws_internet_gateway.this]
}

resource "aws_nat_gateway" "nat_b" {
  allocation_id = aws_eip.nat_b.id
  subnet_id     = var.public_subnets[1]
  depends_on    = [aws_internet_gateway.this]
}


# -------------------------------
# PRIVATE FACING
# -------------------------------


resource "aws_route_table" "privateA" {
  vpc_id = var.vpc_id
  tags = {
    Name = "${var.vpc_name}-private-rt"
  }
}
resource "aws_route_table" "privateB" {
  vpc_id = var.vpc_id
  tags = {
    Name = "${var.vpc_name}-private-rt"
  }
}

resource "aws_route" "private_internet_access_a" {
  route_table_id         = aws_route_table.privateA.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_a.id
}

resource "aws_route" "private_internet_access_b" {
  route_table_id         = aws_route_table.privateB.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_b.id
}

resource "aws_route_table_association" "private_assoc_1" {
  subnet_id      = var.private_subnets[0]
  route_table_id = aws_route_table.privateA.id
}

resource "aws_route_table_association" "private_assoc_2" {
  subnet_id      = var.private_subnets[1]
  route_table_id = aws_route_table.privateB.id
}
# VPC LINK SECURITY GROUP
resource "aws_security_group" "vpc_link_sg" {
  name        = "vpc-link-sg"
  description = "Security group for VPC Link"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound to reach ALB"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
# -------------------------------
# ALB (public)
# -------------------------------
resource "aws_security_group" "alb_sg" {
  name        = "alb-sg"
  description = "Allow inbound HTTP/HTTPS from internal network"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow HTTP from internal CIDR"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.vpc_link_sg.id]
  }

  ingress {
    description = "Allow HTTPS from internal CIDR"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    # cidr_blocks = ["0.0.0.0/0"]
    security_groups = [aws_security_group.vpc_link_sg.id]
  }

  egress {
    description = "Allow ALB to reach backend targets"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_lb" "alb" {
  name               = "public-backend-alb-${var.environment}"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id] # attach your security group
  internal           = true
  subnets = [
    # var.public_subnets[0],
    # var.public_subnets[1]
    var.private_subnets[0],
    var.private_subnets[1]
  ]
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      message_body = "Service not found"
      status_code  = "404"
    }
  }
}

resource "aws_lb_target_group" "users_tg" {
  name     = "users-tg-${var.environment}"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    path = "/api/users/health"
    port = 8080
  }
}

resource "aws_lb_target_group" "clients_tg" {
  name     = "clients-tg-${var.environment}"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    path     = "/api/client/health"
    port     = 8080
    timeout  = 5
    interval = 30
  }
}

resource "aws_lb_target_group" "transactions_tg" {
  name     = "transactions-tg-${var.environment}"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    path     = "/api/transactions/health"
    port     = 8080
    matcher  = "200-399"
    timeout  = 5
    interval = 30
  }
}

resource "aws_lb_target_group" "chatbot_tg" {
  name     = "chatbot-tg-${var.environment}"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    path = "/api/chatbot/health"
    port = 8080
  }
}

resource "aws_lb_target_group" "logging_tg" {
  name     = "logging-tg-${var.environment}"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    path = "/api/logging/health"
    port = 8080
  }
}

resource "aws_lb_listener_rule" "users" {
  listener_arn = aws_lb_listener.http.arn
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.users_tg.arn
  }
  condition {
    path_pattern {
      values = ["/api/users/*"]
    }
  }
}

resource "aws_lb_listener_rule" "clients" {
  listener_arn = aws_lb_listener.http.arn
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.clients_tg.arn
  }
  condition {
    path_pattern {
      values = ["/api/client/*"]
    }
  }
}

resource "aws_lb_listener_rule" "transactions" {
  listener_arn = aws_lb_listener.http.arn
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.transactions_tg.arn
  }
  condition {
    path_pattern {
      values = ["/api/transactions/*"]
    }
  }
}

resource "aws_lb_listener_rule" "chatbot" {
  listener_arn = aws_lb_listener.http.arn
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.chatbot_tg.arn
  }
  condition {
    path_pattern {
      values = ["/api/chatbot/*"]
    }
  }
}

resource "aws_lb_listener_rule" "logging" {
  listener_arn = aws_lb_listener.http.arn
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.logging_tg.arn
  }
  condition {
    path_pattern {
      values = ["/api/logging/*"]
    }
  }
}

#VPC Link
resource "aws_apigatewayv2_vpc_link" "alb_link" {
  name               = "alb-vpc-link"
  security_group_ids = [aws_security_group.vpc_link_sg.id]
  subnet_ids         = var.private_subnets
}

#HTTP API Gateway
resource "aws_apigatewayv2_api" "http_api" {
  name          = "API-Gateway-Production"
  protocol_type = "HTTP"
}

#Integration to ALB
resource "aws_apigatewayv2_integration" "alb_integration" {
  api_id             = aws_apigatewayv2_api.http_api.id
  integration_type   = "HTTP_PROXY"
  integration_method = "ANY"
  integration_uri    = aws_lb_listener.http.arn
  connection_type    = "VPC_LINK"
  connection_id      = aws_apigatewayv2_vpc_link.alb_link.id
}

#API Gateway routes
resource "aws_apigatewayv2_route" "default" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.alb_integration.id}"
}

#Deploy stage
resource "aws_apigatewayv2_stage" "default" {
  api_id = aws_apigatewayv2_api.http_api.id
  name   = "$default"
  # name = "production"
  auto_deploy = true
}