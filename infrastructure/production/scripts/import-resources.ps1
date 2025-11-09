# Helper PowerShell script to import existing AWS resources into Terraform state for this project.
# Edit the placeholders where required (e.g., <oac-id>, <user_pool_id>) and run from the production folder.
# Run: .\import-resources.ps1

Write-Host "Starting Terraform import helper..."

$imports = @(
  "terraform import 'module.client_service.aws_db_subnet_group.rds_subnets' client-service-rds-subnets",
  "terraform import 'module.transaction-service.module.rds.aws_db_subnet_group.transaction_db' transaction-db-subnet-group",
  "terraform import 'module.frontend-s3.aws_s3_bucket.frontend' g4t2-frontend-bucket",
  "# CloudFront OAC: get id via 'aws cloudfront list-origin-access-controls' then replace <oac-id>'",
  "terraform import 'module.frontend-s3.aws_cloudfront_origin_access_control.frontend' <oac-id>",
  "terraform import 'module.networking.aws_lb.alb' public-backend-alb-local",
  "terraform import 'module.networking.aws_lb_target_group.users_tg' users-tg-local",
  "terraform import 'module.networking.aws_lb_target_group.transactions_tg' transactions-tg",
  "# Cognito domain import requires user_pool_id/domain: replace <user_pool_id>",
  "terraform import 'module.user-service.aws_cognito_user_pool_domain.domain' <user_pool_id>/scrooge-bank",
  "terraform import 'module.user-service.module.ec2.aws_iam_role.user_service_role' user-service-ec2-role"
)

foreach ($cmd in $imports) {
  if ($cmd.StartsWith("#")) {
    Write-Host "SKIP: $cmd"
    continue
  }
  Write-Host "Running: $cmd"
  iex $cmd
  if ($LASTEXITCODE -ne 0) {
    Write-Host "Import command failed: $cmd" -ForegroundColor Yellow
  } else {
    Write-Host "OK: $cmd" -ForegroundColor Green
  }
}

Write-Host "Done. Review outputs above and run 'terraform plan' afterwards."