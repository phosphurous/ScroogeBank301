# copy into new file called secrets.tfvars and fill in

# user service
admin_email            = ""
admin_default_password = ""

# temp access key (by right all services should have their own, refer to FE and client)
access_key = ""
secret_key = ""

# frontend
bucket_name = "g4t2-frontend-bucket"
# absolute path of frontend folder. note that UNIX (Mac) path does not start with C:, just /Users/...
frontend_source_path = "C:/Users/Admin/Desktop/cs301-project/frontend"
# frontend_source_path  = "/Users/Admin/Desktop/cs301-project/frontend"
cloudfront_price_class = "PriceClass_100"
frontend_access_key    = ""
frontend_secret_key    = ""

# transactions service
db_password     = ""
db_username     = ""
github_token    = ""
github_username = ""

# logging service
ses_email = ""

# client service
client_service_access_key = ""
client_service_secret_key = ""
