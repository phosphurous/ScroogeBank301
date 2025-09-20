docker build -t user-service . 
docker run -p 8080:8080 user-service
docker run -p 8080:8080 -e TEST_ENV_VAR='test_env_var' user-service 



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