#requires -Version 5.1
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Test-Command($name) {
  return $null -ne (Get-Command $name -ErrorAction SilentlyContinue)
}

function Write-Section($text) {
  Write-Host "`n=== $text ===" -ForegroundColor Cyan
}

Write-Section "Checking prerequisites"
if (-not (Test-Command docker)) { throw "Docker is required. Install Docker Desktop and retry." }

# Determine Compose command (v2 preferred, then fallback to v1)
$global:ComposeMode = $null
if ((Get-Command docker -ErrorAction SilentlyContinue)) {
  $composeV2 = (& docker --help) -match "compose"
  if ($composeV2) { $global:ComposeMode = 'v2' }
}
if (-not $global:ComposeMode) {
  if (Test-Command docker-compose) { $global:ComposeMode = 'v1' }
}
if (-not $global:ComposeMode) {
  throw "Docker Compose not found. Install Docker Desktop (with Compose) or docker-compose binary."
}

function Invoke-Compose {
  param(
    [string]$File,
    [Parameter(Mandatory=$true)][string]$Command,
    [string[]]$Args
  )
  if ($global:ComposeMode -eq 'v2') {
    if ($File) { & docker compose -f $File $Command @Args } else { & docker compose $Command @Args }
  } else {
    if ($File) { & docker-compose -f $File $Command @Args } else { & docker-compose $Command @Args }
  }
}

# Warn if LocalStack Pro token not present
$infraEnv = Join-Path -Path "infrastructure" -ChildPath ".env"
if (-not (Test-Path $infraEnv)) {
  Write-Warning "infrastructure/.env not found. If you use LocalStack Pro, set LOCALSTACK_AUTH_TOKEN there."
} else {
  $hasToken = Select-String -Path $infraEnv -Pattern '^LOCALSTACK_AUTH_TOKEN=' -SimpleMatch -ErrorAction SilentlyContinue
  if (-not $hasToken) { Write-Warning "LOCALSTACK_AUTH_TOKEN not set in infrastructure/.env. LocalStack Pro features may be unavailable." }
}

Write-Section "Ensuring shared Docker network"
$network = 'shared-localstack-net'
$existing = docker network ls --format '{{.Name}}' | Where-Object { $_ -eq $network }
if (-not $existing) {
  docker network create $network | Out-Null
  Write-Host "Created network $network"
} else {
  Write-Host "Network $network already exists"
}

Write-Section "Starting LocalStack (infrastructure/docker-compose.yml)"
Push-Location infrastructure
try {
  Invoke-Compose -File 'docker-compose.yml' -Command up -Args @('-d') | Out-Host
} finally { Pop-Location }

Write-Section "Waiting for LocalStack on :4566"
$deadline = (Get-Date).AddMinutes(3)
$ready = $false
while ((Get-Date) -lt $deadline) {
  try {
    if (Test-NetConnection -ComputerName 'localhost' -Port 4566 -InformationLevel Quiet) { $ready = $true; break }
  } catch {}
  Start-Sleep -Seconds 3
}
if (-not $ready) { throw "LocalStack did not become ready on port 4566 within 3 minutes." }

# Apply infrastructure with Terraform (optional but recommended)
$cognitoPoolId = $null
$cognitoClientId = $null
if (Test-Command terraform) {
  Write-Section "Applying Terraform (infrastructure/production)"
  Push-Location infrastructure/production
  try {
    if (-not (Test-Path .terraform)) { terraform init -input=false | Out-Host }
    terraform apply -auto-approve | Out-Host
    $json = terraform output -json
    if ($LASTEXITCODE -eq 0 -and $json) {
      $outputs = $json | ConvertFrom-Json
      $cognitoPoolId = $outputs.user_pool_id.value
      $cognitoClientId = $outputs.cognito_client_id.value
      Write-Host "Captured Terraform outputs: AWS_COGNITO_USER_POOL_ID=$cognitoPoolId, AWS_COGNITO_USER_POOL_CLIENT_ID=$cognitoClientId"
    } else {
      Write-Warning "Terraform outputs not available; user-service env will remain unset."
    }
  } finally { Pop-Location }
} else {
  Write-Warning "Terraform not found in PATH. Skipping infra apply. Install Terraform to provision Cognito into LocalStack."
}

Write-Section "Preparing SFTP authorized_keys"
$keysDir = Join-Path -Path 'backend/sftp-server' -ChildPath 'keys'
$authKeys = Join-Path $keysDir 'authorized_keys'
if (-not (Test-Path $keysDir)) { New-Item -ItemType Directory -Path $keysDir | Out-Null }
if (-not (Test-Path $authKeys)) { New-Item -ItemType File -Path $authKeys | Out-Null }

Write-Section "Generating docker-compose.override.yml"
$overridePath = Join-Path -Path '.' -ChildPath 'docker-compose.override.yml'
$lines = @()
$lines += 'services:'
$lines += '  user-service:'
$lines += '    environment:'
if ($cognitoClientId) { $lines += "      - AWS_COGNITO_USER_POOL_CLIENT_ID=$cognitoClientId" }
if ($cognitoPoolId) { $lines += "      - AWS_COGNITO_USER_POOL_ID=$cognitoPoolId" }
# Ensure FE envs are present (safe to repeat)
$lines += '  frontend:'
$lines += '    environment:'
$lines += '      - VITE_CLIENT_SERVICE=http://localhost:8082/api'
$lines += '      - VITE_CHATBOT_SERVICE=http://localhost:8002'
$lines += '      - VITE_USER_SERVICE=http://localhost:8080/api/users'
$lines -join "`r`n" | Out-File -FilePath $overridePath -Encoding utf8
Write-Host "Wrote $overridePath"

Write-Section "Starting SFTP server"
Push-Location backend/sftp-server
try {
  Invoke-Compose -File 'docker-compose.yaml' -Command up -Args @('-d') | Out-Host
} finally { Pop-Location }

Write-Section "Starting application stack (root docker-compose.yml)"
Invoke-Compose -File 'docker-compose.yml' -Command up -Args @('-d','--build') | Out-Host

Write-Section "Status"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | Out-Host

Write-Section "Quick links"
Write-Host "Frontend:      http://localhost:5173"
Write-Host "User service:  http://localhost:8080"
Write-Host "Clients:       http://localhost:8082"
Write-Host "Chatbot:       http://localhost:8002"
Write-Host "LocalStack:    http://localhost:4566"
Write-Host "SFTP (demo/password) on port 2222"

Write-Host "`nDone. Use 'docker compose logs -f' to tail logs and 'docker compose down --remove-orphans' to stop." -ForegroundColor Green
