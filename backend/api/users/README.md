## How to run locally
Spin up localstack container
```
cd infrastructure
docker compose up 
cd production
terraform init
terraform apply
```
- Running `terraform apply` outputs `cognito_client_id` and `user_pool_id`
- Add this into `.env`

Run user service 
```
cargo run
```

$env:RUST_LOG="actix_web=debug,actix_server=debug,users=debug"; cargo run



docker build -t user-service . 
docker run -p 8080:8080 user-service
docker run -p 8080:8080 \ 
    -e DEPLOY_ENV=local \
    -e LOCALSTACK_COGNITO_ENDPOINT=http://localhost:4566 \
    -e PRODUCTION_COGNITO_ENDPOINT=https://cognito-idp.ap-southeast-1.amazonaws.com user-service

docker compose up --build

http://localhost:8080



3 roles
superuser - root admin (cannot be deleted)
admin 
agent


(authenticated as admin)
create - require email, role
disable
update



unauthenticated
authenticate user
reset pw -> require some form of 2FA

http://localhost:4566/_aws/cognito-idp/login?response_type=code&client_id=q9pod2z8v52cvqpd38jrb7rml7&redirect_uri=http://localhost:8080/api/users/auth/callback