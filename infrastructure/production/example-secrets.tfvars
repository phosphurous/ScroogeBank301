# copy into new file called secrets.tfvars and fill in

# user service
admin_email            = ""
admin_default_password = ""

# prod access key
access_key = ""
secret_key = ""

# frontend
bucket_name = "g4t2-frontend-bucket"
# absolute path to frontend folder. note that UNIX (Mac) path does not start with C:, just /Users/...
frontend_source_path = "C:/Users/Admin/Desktop/cs301-project/frontend"
# frontend_source_path  = "/Users/Admin/Desktop/cs301-project/frontend"
frontend_access_key = ""
frontend_secret_key = ""

# transactions service
db_password         = "postgresadmin"
db_username         = "Passw0rd"
github_token        = "" # create a classic token on github
github_username     = ""
eventbridge_api_key = ""
teams_webhook_url   = ""

# logging service
ses_email = ""

# client service
client_service_access_key = ""
client_service_secret_key = ""
clientdb_password         = ""
clientdb_username         = ""