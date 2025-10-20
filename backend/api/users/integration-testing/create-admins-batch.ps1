$token = "eyJhbGciOiJSUzI1NiIsImtpZCI6IjNhZjYzMTE0LTM2MTctNDQyYy05ZjI0LTlkODVhZTA0OTRkZCIsInR5cCI6IkpXVCJ9.eyJleHAiOjE3NjA5NDE3OTcsImlzcyI6Imh0dHA6Ly9sb2NhbGhvc3QubG9jYWxzdGFjay5jbG91ZDo0NTY2L2FwLXNvdXRoZWFzdC0xXzI0MDQ3N2MwNzZlNjQ4MWQ4NzIyNGM3Yzc0MzNiNmI0Iiwic3ViIjoiMWRlMzc3MGEtNTlhNy00MjNmLTlmNDItNzQ5ZGI0ZDkzMDNkIiwiYXV0aF90aW1lIjoxNzYwOTM4MTk3LCJpYXQiOjE3NjA5MzgxOTcsImV2ZW50X2lkIjoiNGUwMDRlN2YtZjJmMC00NzVjLWE0YTUtMWIyOTQ2MTNlMTNiIiwidG9rZW5fdXNlIjoiYWNjZXNzIiwianRpIjoiYWQwYjk2OWQtZDg2OS00OTg2LTkwNjMtZDQyOTY5YjNiZDUyIiwidXNlcm5hbWUiOiIxZGUzNzcwYS01OWE3LTQyM2YtOWY0Mi03NDlkYjRkOTMwM2QiLCJjbGllbnRfaWQiOiJpZnBnMmI0cG92c2FpMTA3a2g3aHdicnoyayIsImNvZ25pdG86Z3JvdXBzIjpbInN1cGVyYWRtaW4iXSwic2NvcGUiOiJhd3MuY29nbml0by5zaWduaW4udXNlci5hZG1pbiJ9.RH0RMGepC53oTOVWkHCDH-X-6wNesJzCoI775MMD_THpRqjUE05nA1-56Q3WJIaa8t-giwAH7rL3L3RA3WRbqVagZnBDaOmjWA4oUFCFgW34kzaBelrW7LG1bQSHh5NiFsy1EejsRs3Ui4IeVvL-Jr6m1egRbJzag3iDU9-tTIpojXlsvuD6m0iyxdJQF1cUxGvSizmjaP17nyTjt_UgX3r-RYlOvVFoWwLn2TNokIX-WudAExOINFmq880bjKp4XfgU6Gk8NXy9XozOgsP1m6iXlDtN2CsibTzDCcBsfTtxgtDKUbmXkFGn4NsYYfs1hnCg1kPsSWa5V7tA24aq8A"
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
