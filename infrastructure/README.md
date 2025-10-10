pip install terraform-local
https://docs.localstack.cloud/aws/integrations/infrastructure-as-code/terraform/

cd infrastructure
docker compose up 

cd infrastructure/production
terraform init
terraform validate
terraform plan
terraform apply -var-file="<name>.tfvars" (-var-file="<secretsIFhave>.tfvars" ->optional)


pre-req:https://graphviz.org/download/
add to env

DO NOT USE POWERSHELL, cmd is okay, linux should be okay
terraform graph | dot -Tpng >graph/date.png