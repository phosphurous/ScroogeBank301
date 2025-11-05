resource "aws_instance" "logging_service" {
  ami           = var.ami_id
  instance_type = var.instance_type
  iam_instance_profile = aws_iam_instance_profile.logging_profile.name
  user_data     = var.user_data

  tags = {
    Name = "LoggingService"
  }
}

resource "aws_iam_instance_profile" "logging_profile" {
  name = "logging-instance-profile"
  role = aws_iam_role.logging_role.name
}
