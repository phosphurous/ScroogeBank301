# Transaction Service EC2 Monitoring
/*
resource "aws_cloudwatch_metric_alarm" "transaction_ec2_failed" {
  alarm_name          = "transaction-service-ec2-failed"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  alarm_description   = "Alert when transaction EC2 fails"
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = var.transaction_instance_id
  }

  alarm_actions = [var.lambda_arn]
}*/

resource "aws_cloudwatch_metric_alarm" "transaction_ec2_high_usage" {
  alarm_name          = "transaction-service-ec2-high-usage"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alert when transaction EC2 has high CPU usage"
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = var.transaction_instance_id
  }

  alarm_actions = [var.lambda_arn]
}