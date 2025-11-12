# # Transaction Service EC2 Monitoring
# resource "aws_cloudwatch_metric_alarm" "transaction_ec2_high_usage" {
#   alarm_name          = "transaction-service-ec2-high-usage"
#   comparison_operator = "GreaterThanThreshold"
#   evaluation_periods  = 1
#   metric_name         = "CPUUtilization"
#   namespace           = "AWS/EC2"
#   period              = 300
#   statistic           = "Average"
#   threshold           = 80
#   alarm_description   = "Alert when transaction EC2 has high CPU usage"
#   treat_missing_data  = "notBreaching"

#   dimensions = {
#     InstanceId = var.transaction_instance_id
#   }

#   alarm_actions = [var.lambda_arn]
# }

# Transaction Service ASG Monitoring
resource "aws_cloudwatch_metric_alarm" "transaction_ec2_high_usage" {
  alarm_name          = "transaction-service-asg-high-usage" 
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1 #OG is 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60                                    
  statistic           = "Average"
  threshold           = 70                  #70% threshold
  alarm_description   = "Alert when transaction ASG has high CPU usage"
  treat_missing_data  = "notBreaching"

  dimensions = {
    #Monitor ASG
    AutoScalingGroupName = var.asg_name
  }

  alarm_actions = [
    var.lambda_arn,
    #Add Scale Up
    var.scale_up_policy_arn
  ]
}

# NEW: Low CPU alarm for scale-down
resource "aws_cloudwatch_metric_alarm" "transaction_ec2_low_usage" {
  alarm_name          = "transaction-service-asg-low-usage"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 30
  alarm_description   = "Alert when transaction ASG has low CPU usage"
  treat_missing_data  = "notBreaching"

  dimensions = {
    AutoScalingGroupName = var.asg_name
  }

  alarm_actions = [
    var.lambda_arn,
    var.scale_down_policy_arn
  ]
}
