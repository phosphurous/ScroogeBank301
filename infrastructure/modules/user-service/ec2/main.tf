resource "aws_security_group" "user_service_sg" {
  name        = "user-service-sg"
  description = "Allow ALB"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [var.alb_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}
data "aws_iam_policy_document" "user_service_permissions" {
  statement {
    effect = "Allow"
    actions = [
      "cognito-idp:ListUsersInGroup",
      "cognito-idp:AdminEnableUser",
      "cognito-idp:AdminSetUserMFAPreference",
      "cognito-idp:AdminCreateUser",
      "cognito-idp:AdminDisableUser",
      "cognito-idp:AdminSetUserPassword",
      "cognito-idp:AdminAddUserToGroup",
      "cognito-idp:AdminListGroupsForUser",
      "cognito-idp:AdminGetUser",
      "cognito-idp:AdminResetUserPassword"
    ]
    # principals {
    #   type        = "Service"
    #   identifiers = ["ec2.amazonaws.com"]
    # }
    resources = ["*"]
  }
  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject"
    ]
    resources = ["arn:aws:s3:::g4t2-user-service/.env"]
  }
}

resource "aws_iam_role" "user_service_role" {
  name               = "user-service-ec2-role-${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.service_tags
}

resource "aws_iam_role_policy" "user_service_policy" {
  name   = "user-service-cognito-policy"
  role   = aws_iam_role.user_service_role.id
  policy = data.aws_iam_policy_document.user_service_permissions.json
}

resource "aws_iam_instance_profile" "user_service_ec2_profile" {
  name = "UserServiceEC2InstanceProfile-${var.environment}"
  role = aws_iam_role.user_service_role.name
}

data "template_file" "userdata" {
  template = file("${path.module}/userdata.sh")

  vars = {
    frontend_domain   = var.frontend_domain
    cognito_client_id = var.cognito_client_id
    user_pool_id      = var.user_pool_id
  }
}

locals {
  userdata = templatefile("${path.module}/userdata.sh", {
    frontend_domain   = var.frontend_domain
    cognito_client_id = var.cognito_client_id
    user_pool_id      = var.user_pool_id
  })
}

resource "aws_launch_template" "user_service" {
  name_prefix            = "user-service-"
  key_name               = "ec2-access"
  image_id               = var.ami
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.user_service_sg.id]
  iam_instance_profile {
    name = aws_iam_instance_profile.user_service_ec2_profile.name
  }
  user_data = base64encode(local.userdata)

  tag_specifications {
    resource_type = "instance"
    tags          = merge(var.service_tags, { env = "dev", role = "web" })
  }

  # this will give a public ip address mutually exclusive with vpc_security_group_ids
  # network_interfaces {
  #   associate_public_ip_address = true
  #   device_index = 0
  #   security_groups = [aws_security_group.user_service_sg.id]
  # }
}

resource "aws_autoscaling_group" "user_service" {
  name             = "user-service-asg-${var.environment}"
  max_size         = var.max_size
  min_size         = 2
  desired_capacity = 2
  launch_template {
    id      = aws_launch_template.user_service.id
    version = "$Latest"
  }

  vpc_zone_identifier = [
    var.subnet_az1,
    var.subnet_az2
  ]
  target_group_arns = [var.target_group_arn]

  # Optional health checks & termination policies
  health_check_type         = "EC2"
  health_check_grace_period = 300
  force_delete              = true

  dynamic "tag" {
    for_each = [
      for k, v in var.service_tags : {
        key                 = k
        value               = v
        propagate_at_launch = true
      }
    ]
    content {
      key                 = tag.value.key
      value               = tag.value.value
      propagate_at_launch = tag.value.propagate_at_launch
    }
  }

  tag {
    key                 = "Name"
    value               = "user-service"
    propagate_at_launch = true
  }

  # plus your other tags

}

resource "aws_autoscaling_policy" "scale_up" {
  name                   = "scale-up-policy"
  scaling_adjustment     = 1 # Add 1 instance
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.user_service.name
}
#Scale Down Policy (Custom because have more control to utilize the alarm)
resource "aws_autoscaling_policy" "scale_down" {
  name                   = "scale-down-policy"
  scaling_adjustment     = -1 # Remove 1 instance
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.user_service.name
}
