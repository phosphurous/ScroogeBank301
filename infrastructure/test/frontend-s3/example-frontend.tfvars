# copy and rename: frontend.tfvars
# terraform apply -var-file="frontend.tfvars"

bucket_name            = "g4t2-frontend-bucket"
build_path             = "/Users/sharlenetio/Desktop/G4T2/frontend/dist"
cloudfront_price_class = "PriceClass_100"
access_key             = "test"
secret_key             = "test"
# acm_certificate_arn = ""
# domain_names = [ "scrooge-g4t2.com" ]
# use_custom_domain = true