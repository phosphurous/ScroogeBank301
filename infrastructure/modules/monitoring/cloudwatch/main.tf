# Transaction Service EC2 Monitoring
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