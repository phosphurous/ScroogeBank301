resource "aws_launch_template" "user_service" {
  name_prefix   = "user-service-"
  image_id      = var.ami
  instance_type = var.instance_type

  tag_specifications {
    resource_type = "instance"
    tags = merge(var.service_tags, { env = "dev", role = "web" })
  }
}

resource "aws_autoscaling_group" "user_service" {
  name                      = "user-service-asg"
  max_size                  = var.max_size
  min_size                  = 2
  desired_capacity          = 2
  launch_template {
    id      = aws_launch_template.user_service.id
    version = "$Latest"
  }

  vpc_zone_identifier = [
    var.subnet_az1,
    var.subnet_az2   
  ]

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
}
