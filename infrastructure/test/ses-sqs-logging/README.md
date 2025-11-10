# AWS test stack: SES + SQS + Logging service

This minimal Terraform stack deploys only:

- An SQS queue (for message ingestion)
- SES email + domain identities (for email send/receive testing)
- A tiny EC2 instance with IAM permissions to read from the SQS queue and write CloudWatch Logs ("logging service")

## Prerequisites

- Terraform >= 1.3
- AWS credentials configured in your environment with permissions for SQS, SES, EC2, IAM, and CloudWatch
- An accessible email address for SES verification (you must click the AWS verification email)
- A valid AMI ID in your chosen region (e.g., Amazon Linux 2)

## Quick start

1. Set variables (recommended via a tfvars file):

Example `aws-test.auto.tfvars`:

```
region     = "ap-southeast-1"
ses_email  = "you@example.com"
ses_domain = "" # optional; leave empty to skip domain verification (production uses empty default)
ami_id     = "" # leave empty unless you set enable_logging = true
enable_logging = false # set to true to create the EC2 logging instance (requires a valid ami_id)
queue_name = "g4t2-test-logging-queue"
```

2. Init, plan, apply:

```powershell
# From this folder
terraform init
terraform plan -out plan.tfplan
terraform apply plan.tfplan
```

3. Verify SES:

- Check AWS SES > Identities for the email identity; click the verification link sent to `ses_email`.
- Domain identity will be "pending" until you add the DNS records to your DNS provider (Route 53 or external).

4. Verify SQS and logging instance:

- AWS SQS > Queues should show the queue; copy its URL and ARN from Terraform outputs.
- AWS EC2 > Instances should show one "LoggingService" instance running.

(Optional) You can SSH into the instance and install a consumer that reads from the queue. The instance has an IAM role allowing SQS receive/delete and CloudWatch log writes.

## Clean up

```powershell
terraform destroy -auto-approve
```

## Notes

- This stack targets real AWS (no LocalStack endpoints).
 - To match production behavior, this test stack defaults to not creating the EC2 logging instance. Set `enable_logging = true` and provide a valid `ami_id` to create the instance.