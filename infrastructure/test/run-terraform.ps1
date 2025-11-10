<#
.SYNOPSIS
    Run terraform init and apply/destroy for all services under this test folder.

.DESCRIPTION
    This script searches each immediate subdirectory for Terraform (*.tf) files.
    For each directory that contains Terraform files it runs `terraform init`,
    then `terraform apply` (default) or `terraform destroy` when -Action destroy is set.

.PARAMETER Action
    apply (default) or destroy

.PARAMETER Services
    Optional list of service directory names to limit the run. If omitted, all
    directories with Terraform files will be processed.

.PARAMETER AutoApprove
    When set, passes -auto-approve to apply/destroy so no interactive prompt occurs.

.EXAMPLE
    .\run-terraform.ps1 -Action apply
    Initializes and applies all service terraform stacks under this folder.

.EXAMPLE
    .\run-terraform.ps1 -Action destroy -Services client-service,transactions -AutoApprove
    Destroys only the client-service and transactions stacks non-interactively.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('apply','destroy')]
    [string]$Action = 'apply',

    [Parameter(Mandatory=$false)]
    [string[]]$Services = @(),

    [switch]$AutoApprove,

    [Parameter(Mandatory=$false)]
    [string[]]$VarFiles = @(),

    [Parameter(Mandatory=$false)]
    [string[]]$Vars = @(),

    [switch]$DryRun
)

function Write-Header($text){
    Write-Host "`n=========================================" -ForegroundColor Cyan
    Write-Host $text -ForegroundColor Cyan
    Write-Host "=========================================`n" -ForegroundColor Cyan
}

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Write-Header "Terraform multi-service runner (folder: $ScriptRoot)"

if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: terraform CLI not found in PATH. Install terraform and ensure it's on PATH." -ForegroundColor Red
    exit 2
}

# Find candidate service directories (immediate subfolders)
$dirs = Get-ChildItem -Path $ScriptRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $hasTf = Get-ChildItem -Path $_.FullName -Filter "*.tf" -File -ErrorAction SilentlyContinue
    if ($hasTf) { $_ }
}

if ($Services.Count -gt 0) {
    # Filter by names provided by user (exact match)
    $names = $Services | ForEach-Object { $_.Trim() }
    $dirs = $dirs | Where-Object { $names -contains $_.Name }
    if (-not $dirs) {
        Write-Host "No matching service directories found for: $($names -join ', ')" -ForegroundColor Yellow
        exit 0
    }
}

$summary = [System.Collections.Generic.List[string]]::new()

foreach ($d in $dirs) {
    Write-Header "Processing service: $($d.Name)"
    Push-Location $d.FullName
    try {
        Write-Host "Running: terraform init" -ForegroundColor Green
        & terraform init -input=false
        if ($LASTEXITCODE -ne 0) {
            Write-Host "terraform init failed in $($d.Name) with exit code $LASTEXITCODE" -ForegroundColor Red
            $summary.Add("$($d.Name): init FAILED (exit $LASTEXITCODE)")
            Pop-Location
            break
        }

        if ($Action -eq 'apply') {
            $cmd = 'apply'
        } else {
            $cmd = 'destroy'
        }

        # build terraform args, including var-files and inline vars
        $args = @()
        $args += $cmd

        # discover var-files in the service folder
        $foundVarFiles = @()
        if ($VarFiles.Count -gt 0) {
            foreach ($vf in $VarFiles) {
                $vfPath = if ([System.IO.Path]::IsPathRooted($vf)) { $vf } else { Join-Path $d.FullName $vf }
                if (Test-Path $vfPath) { $foundVarFiles += $vfPath } else { Write-Host "Warning: specified var-file not found: $vfPath" -ForegroundColor Yellow }
            }
        }
        # auto-discover common varfiles
        $auto = Get-ChildItem -Path $d.FullName -Include '*.tfvars','*.auto.tfvars' -File -ErrorAction SilentlyContinue
        if ($auto) { $foundVarFiles += ($auto | ForEach-Object { $_.FullName }) }

        foreach ($vf in $foundVarFiles) { $args += "-var-file=$vf" }

        # dev.env support: parse KEY=VALUE pairs and pass as -var KEY=VALUE
        $devEnv = Join-Path $d.FullName 'dev.env'
        if (Test-Path $devEnv) {
            Get-Content $devEnv | ForEach-Object {
                $line = $_.Trim()
                if ($line -and -not $line.StartsWith('#')) {
                    $parts = $line -split '=',2
                    if ($parts.Count -eq 2) {
                        $k = $parts[0].Trim(); $v = $parts[1].Trim()
                        $args += "-var=$k=$v"
                    }
                }
            }
        }

        # inline vars passed via -Vars param (each element should be key=value)
        if ($Vars.Count -gt 0) {
            foreach ($kv in $Vars) { $args += "-var=$kv" }
        }

        if ($AutoApprove.IsPresent) { $args += '-auto-approve' }

        if ($DryRun.IsPresent) {
            # For dry-run, show plan (or plan -destroy) with the same var args
            if ($cmd -eq 'apply') {
                $planArgs = @('plan') + ($foundVarFiles | ForEach-Object { "-var-file=$_" }) + ($Vars | ForEach-Object { "-var=$_" })
                Write-Host "DRYRUN: terraform $($planArgs -join ' ')" -ForegroundColor Yellow
                $summary.Add("$($d.Name): DRYRUN plan")
                Pop-Location
                continue
            } else {
                $planArgs = @('plan','-destroy') + ($foundVarFiles | ForEach-Object { "-var-file=$_" }) + ($Vars | ForEach-Object { "-var=$_" })
                Write-Host "DRYRUN: terraform $($planArgs -join ' ')" -ForegroundColor Yellow
                $summary.Add("$($d.Name): DRYRUN destroy-plan")
                Pop-Location
                continue
            }
        }

        Write-Host "Running: terraform $($args -join ' ')" -ForegroundColor Green
        & terraform @args
        $exit = $LASTEXITCODE
        if ($exit -eq 0) {
            Write-Host "terraform $cmd completed for $($d.Name)" -ForegroundColor Green
            $summary.Add("$($d.Name): $cmd OK")
        } else {
            Write-Host "terraform $cmd failed for $($d.Name) with exit code $exit" -ForegroundColor Red
            $summary.Add("$($d.Name): $cmd FAILED (exit $exit)")
            Pop-Location
            break
        }
    } catch {
        Write-Host "Exception while processing $($d.Name): $_" -ForegroundColor Red
        $summary.Add("$($d.Name): EXCEPTION")
        Pop-Location
        break
    } finally {
        if ((Get-Location).ProviderPath -ne $ScriptRoot) { Pop-Location }
    }
}

Write-Header "Summary"
foreach ($s in $summary) { Write-Host $s }

Write-Host "Done." -ForegroundColor Cyan
