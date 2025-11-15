# Archive Lambda function code
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda_function.py"
  output_path = "${path.module}/lambda_function.zip"
}

# Lambda IAM Role
resource "aws_iam_role" "lambda_role" {
  name = "cloudwatch-teams-lambda-role-${var.asg_name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# Lambda basic execution policy
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda Function
resource "aws_lambda_function" "teams_notifier" {
  filename          = data.archive_file.lambda_zip.output_path
  function_name     = "cloudwatch-teams-notifier-${var.asg_name}"
  role              = aws_iam_role.lambda_role.arn
  handler           = "lambda_function.lambda_handler"
  source_code_hash  = data.archive_file.lambda_zip.output_base64sha256
  runtime           = "python3.10"
  timeout           = 30

  environment {
    variables = {
      TEAMS_WEBHOOK_URL = var.teams_webhook_url
    }
  }
}

# Allow CloudWatch to invoke Lambda
resource "aws_lambda_permission" "allow_cloudwatch" {
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.teams_notifier.function_name
  principal     = "lambda.alarms.cloudwatch.amazonaws.com"
}