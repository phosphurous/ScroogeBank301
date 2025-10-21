$token = "<jwt token>"
$endpoint = "http://localhost:8080/api/users/admin/create"

for ($i = 1; $i -le 50; $i++) {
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
for ($i = 51; $i -le 100; $i++) {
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
