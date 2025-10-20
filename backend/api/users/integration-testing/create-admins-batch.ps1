$token = "eyJhbGciOiJSUzI1NiIsImtpZCI6ImI3NGEyMjUwLTMzYWQtNGQyZC1hODhhLWFlZTkzYTdkMGE3NCIsInR5cCI6IkpXVCJ9.eyJleHAiOjE3NjA0NTAyNzYsImlzcyI6Imh0dHA6Ly9sb2NhbGhvc3QubG9jYWxzdGFjay5jbG91ZDo0NTY2L2FwLXNvdXRoZWFzdC0xXzIyYjQ2YmE1M2U1ZTQ3MmM5MTg5MzVkOWJiY2RmOGMyIiwic3ViIjoiY2NlZGI2OWUtM2ZkMy00OWRmLWI2NzAtNTY5MGQwNTRlZGE5IiwiYXV0aF90aW1lIjoxNzYwNDQ2Njc2LCJpYXQiOjE3NjA0NDY2NzYsImV2ZW50X2lkIjoiMmZjZTkyZDItYmRhNy00YzBjLTljNzItNDM2ZDVkMDhmYjIxIiwidG9rZW5fdXNlIjoiYWNjZXNzIiwianRpIjoiYTZjZjI4YzYtYTExMy00ZjhiLTg0OGItNjNkYWRlMDVlYmFlIiwidXNlcm5hbWUiOiJjY2VkYjY5ZS0zZmQzLTQ5ZGYtYjY3MC01NjkwZDA1NGVkYTkiLCJjbGllbnRfaWQiOiJqc3N2Z3VuOHliZ3l3OGJoNHViMnd3NngzZCIsImNvZ25pdG86Z3JvdXBzIjpbInN1cGVyYWRtaW4iXSwic2NvcGUiOiJhd3MuY29nbml0by5zaWduaW4udXNlci5hZG1pbiJ9.WRAZVLFpN7O66MFp2-ZEP4SSrndqSZXGnDgp0VI-Cr65GrFMjf2_JdTlPMZnDfOupqW2Abond3gBakMYMZkEYSdRySj-VOjb7MzqYS7k9Sz2kactUjFfdYo08GvI7mabEIj1uvu-cVze6KaN_plJZYdzf-gCgm1BQS8Sk2Q1lvQbIddLjlu5X1uAPAJ0eZaQ4tTHsShhHRX4WekOI8gWLu-AXHIfe1NKY-xAlJopKqnWj5t9VzZH8M2_EUMHkSoUrICAMTOysmxlG9rznCXLhh5ZnEAB4RN8PLlGUWXPMiAXf1uRlvrvBDMBW7njlQeTuYz7SttcMG0TngGSp4eyCQ"
$endpoint = "http://localhost:8080/api/users/admin/create"

for ($i = 1; $i -le 200; $i++) {
    $email = "hello$i@gmail.com"

    $body = @{
        email = $email
        role  = "admin"
    } | ConvertTo-Json

    $headers = @{
        "Authorization" = "Bearer $token"
        "Content-Type"  = "application/json"
    }

    try {
        $response = Invoke-RestMethod -Uri $endpoint -Method Post -Body $body -Headers $headers
        Write-Host "Created user $email successfully."
    }
    catch {
        Write-Warning "Failed to create user $email. Error: $_"
    }
}
for ($i = 201; $i -le 400; $i++) {
    $email = "hello$i@gmail.com"

    $body = @{
        email = $email
        role  = "agent"
    } | ConvertTo-Json

    $headers = @{
        "Authorization" = "Bearer $token"
        "Content-Type"  = "application/json"
    }

    try {
        $response = Invoke-RestMethod -Uri $endpoint -Method Post -Body $body -Headers $headers
        Write-Host "Created user $email successfully."
    }
    catch {
        Write-Warning "Failed to create user $email. Error: $_"
    }
}
