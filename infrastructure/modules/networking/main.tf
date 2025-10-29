# create an outbound connection so NAT GATEWAY can access AWS SERVICES
# -------------------------------
# PUBLIC FACING
# -------------------------------
resource "aws_internet_gateway" "this" {
  vpc_id = var.vpc_id
  tags = {
    Name = "${var.vpc_name}-igw"
  }
}
resource "aws_eip" "nat_a" {
  domain   = "vpc"
}

resource "aws_eip" "nat_b" {
  domain   = "vpc"
}
# CREATE NAT GATEWAY so that private resources can access AWS SERVICES thru NAT
resource "aws_nat_gateway" "nat_a" {
  allocation_id = aws_eip.nat_a.id
  subnet_id     = var.public_subnets[0]
  depends_on = [aws_internet_gateway.this]
}

resource "aws_nat_gateway" "nat_b" {
  allocation_id = aws_eip.nat_b.id
  subnet_id     = var.public_subnets[1]
  depends_on = [aws_internet_gateway.this]
}

# Route table for public subnet (direct IGW)
resource "aws_route_table" "public" {
  vpc_id = var.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }
}
# -------------------------------
# PRIVATE FACING
# -------------------------------


resource "aws_route_table" "private" {
  vpc_id = var.vpc_id
  tags = {
    Name = "${var.vpc_name}-private-rt"
  }
}

resource "aws_route" "internet_access" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "private_assoc_1" {
  subnet_id      = var.private_subnets[0]
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_assoc_2" {
  subnet_id      = var.private_subnets[1]
  route_table_id = aws_route_table.private.id
}



# -------------------------------
# 3️⃣ ALB (public)
# -------------------------------
resource "aws_lb" "alb" {
  name               = "private-backend-alb"
  load_balancer_type = "application"
  security_groups    = [] # attach your security group
  subnets            = [
    var.public_subnets[0],
    var.public_subnets[1]
  ]
}

resource "aws_lb_target_group" "tg" {
  name     = "private-backend-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
}

resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}
