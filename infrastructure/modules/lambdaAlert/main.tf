resource "aws_iam_role" "lambda_exec_role" {
  name = "lambda_exec_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = { Service = "lambda.amazonaws.com" },
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

#To have ALL EC2 use this topic when up PROD
resource "aws_sns_topic" "alert_topic" {
  name = "cloudwatch-alert-topic"
}

resource "aws_sns_topic_policy" "allow_cloudwatch" {
  arn    = aws_sns_topic.alert_topic.arn
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        },
        Action   = "SNS:Publish",
        Resource = aws_sns_topic.alert_topic.arn
      }
    ]
  })
}

resource "aws_lambda_permission" "allow_sns" {
  statement_id  = "AllowSNSInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.alert_lambda.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.alert_topic.arn
}

resource "aws_sns_topic_subscription" "lambda_sub" {
  topic_arn = aws_sns_topic.alert_topic.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.alert_lambda.arn
}

resource "aws_lambda_function" "alert_lambda" {
  filename         = "${path.module}/lambda.zip"
  function_name    = "alert_lambda"
  handler          = "lambda_function.handler"
  runtime          = "python3.9"
  role             = aws_iam_role.lambda_exec_role.arn
  source_code_hash = filebase64sha256("${path.module}/lambda.zip")

  environment {
    variables = {
      TEAMS_WEBHOOK_URL = var.teams_webhook_url
    }
  }
}

# to remove this when pushing to PROD. JUST AN EXAMPLE TEST
resource "aws_cloudwatch_metric_alarm" "example_alarm" {
  alarm_name          = "TestAlarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Alarm if there are any Lambda errors"
  alarm_actions       = [aws_sns_topic.alert_topic.arn] 
  dimensions = {
    FunctionName = "alert_lambda"
  }
}