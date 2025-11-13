# Terraform test runner

This folder contains a helper script to run `terraform init` and `terraform apply` (or `destroy`) across all test services in this directory.

Script: `run-terraform.ps1`

Usage (PowerShell):

- Run apply for all services (interactive confirm for each apply unless you use -AutoApprove):

    .\run-terraform.ps1 -Action apply

- Run apply non-interactively for all services:

    .\run-terraform.ps1 -Action apply -AutoApprove

Var files and inline vars

- Pass one or more var-files (relative to each service folder or absolute):

    .\run-terraform.ps1 -Action apply -VarFiles 'aws-test.auto.tfvars','shared.tfvars' -AutoApprove

- Pass inline vars directly (key=value form):

    .\run-terraform.ps1 -Action apply -Vars 'ses_email=you@example.com','region=ap-southeast-1' -AutoApprove

- Dry-run (prints terraform plan commands instead of executing):

    .\run-terraform.ps1 -Action destroy -Services 'ses-sqs-logging' -DryRun

Notes about var files and dev.env:
- The runner will auto-discover `*.tfvars` and `*.auto.tfvars` files inside each service folder and pass them to Terraform.
- If a `dev.env` file exists in a service folder, the script will parse simple KEY=VALUE lines and pass them to Terraform as `-var KEY=VALUE`.
- You can explicitly specify var-files using `-VarFiles`. If you provide filenames they will be resolved relative to each service folder unless an absolute path is given.

- Destroy specific services non-interactively:

    .\run-terraform.ps1 -Action destroy -Services client-service,transactions -AutoApprove

Notes:
- The script searches immediate subdirectories of this folder for Terraform files (`*.tf`).
- You must have the `terraform` CLI installed and available on your PATH.
- The script runs commands sequentially and stops on the first failure, printing a summary at the end.

If you want parallel execution or custom varfiles, modify the script accordingly.


.\run-terraform.ps1 -Action destroy -VarFiles '../../production/secrets.tfvars' -AutoApprove
