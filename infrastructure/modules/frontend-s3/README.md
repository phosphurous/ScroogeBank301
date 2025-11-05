
## How to terraform
1. `npm run build` on frontend
2. set compulsory variables in `frontend.tfvars`
3. `terraform init`
4. `terraform plan --var-file="frontend.tfvars"`
5. `terraform apply --var-file="frontend.tfvars"`
6. access cloudfront distribution eg `https://d1234abcd5678.cloudfront.net`
7. `terraform destroy --var-file="frontend.tfvars"`

How to request for ACM certificate (optional)
```
aws acm request-certificate \\n  --domain-name scrooge-g4t2.com \\n  --subject-alternative-names www.scrooge-g4t2.com \\n  --validation-method DNS \\n  --region us-east-1
```

## Price Class
PriceClass_100 (NOT RECOMMENDED FOR ASIA) ❌

Covers: US, Canada, Europe only
Singapore users hit these edge locations (slow)
Cost: Cheapest
Asia Performance: Poor

PriceClass_200 (RECOMMENDED FOR ASIA) ✅

Covers: US, Canada, Europe, Asia, Middle East, Africa
Includes Singapore edge locations!
Cost: Medium
Asia Performance: Excellent

PriceClass_All (BEST PERFORMANCE) ⭐

Covers: All edge locations worldwide
Cost: Most expensive
Global Performance: Best
