# copy and rename: frontend.tfvars
# terraform apply -var-file="frontend.tfvars"

bucket_name = "g4t2-frontend-bucket"
build_path  = "../../frontend/dist"
domain_name = "scrooge-g4t2.com"
access_key  = "xxx"
secret_key  = "xxx"