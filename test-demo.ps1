# Fraud Detection System - Quick Demo Script
# Run this in PowerShell to test the system

Write-Host "=== Fraud Detection System Demo ===" -ForegroundColor Green
Write-Host ""

# Test 1: Normal transaction (no alert)
Write-Host "1. Sending normal transaction (Rs 5,000)..." -ForegroundColor Yellow
$body1 = @{
    account = "12345"
    amount = 5000
    location = "Delhi"
} | ConvertTo-Json

try {
    $response1 = Invoke-WebRequest -Uri "http://localhost:3000/transaction" -Method POST -ContentType "application/json" -Body $body1
    Write-Host "   ✓ Transaction sent successfully" -ForegroundColor Green
    Write-Host "   Response: $($response1.Content)" -ForegroundColor Gray
} catch {
    Write-Host "   ✗ Error: $_" -ForegroundColor Red
}

Start-Sleep -Seconds 2

# Test 2: Large transaction (HIGH alert)
Write-Host ""
Write-Host "2. Sending large transaction (Rs 15,000) - Should trigger HIGH alert..." -ForegroundColor Yellow
$body2 = @{
    account = "67890"
    amount = 15000
    location = "Mumbai"
} | ConvertTo-Json

try {
    $response2 = Invoke-WebRequest -Uri "http://localhost:3000/transaction" -Method POST -ContentType "application/json" -Body $body2
    Write-Host "   ✓ Transaction sent successfully" -ForegroundColor Green
    Write-Host "   Response: $($response2.Content)" -ForegroundColor Gray
} catch {
    Write-Host "   ✗ Error: $_" -ForegroundColor Red
}

Start-Sleep -Seconds 2

# Test 3: Suspicious location (MEDIUM alert)
Write-Host ""
Write-Host "3. Sending transaction from suspicious location - Should trigger MEDIUM alert..." -ForegroundColor Yellow
$body3 = @{
    account = "99999"
    amount = 8000
    location = "Unknown"
} | ConvertTo-Json

try {
    $response3 = Invoke-WebRequest -Uri "http://localhost:3000/transaction" -Method POST -ContentType "application/json" -Body $body3
    Write-Host "   ✓ Transaction sent successfully" -ForegroundColor Green
    Write-Host "   Response: $($response3.Content)" -ForegroundColor Gray
} catch {
    Write-Host "   ✗ Error: $_" -ForegroundColor Red
}

Start-Sleep -Seconds 2

# Test 4: Check alerts
Write-Host ""
Write-Host "4. Fetching alerts..." -ForegroundColor Yellow
try {
    $alerts = Invoke-WebRequest -Uri "http://localhost:3000/alerts" -UseBasicParsing
    $alertData = $alerts.Content | ConvertFrom-Json
    Write-Host "   ✓ Found $($alertData.Count) alert(s)" -ForegroundColor Green
    
    if ($alertData.Count -gt 0) {
        Write-Host ""
        Write-Host "   Alerts:" -ForegroundColor Cyan
        foreach ($alert in $alertData) {
            Write-Host "   - [$($alert.severity)] $($alert.message)" -ForegroundColor White
        }
    }
} catch {
    Write-Host "   ✗ Error: $_" -ForegroundColor Red
}

Write-Host ""
Write-Host "=== Demo Complete ===" -ForegroundColor Green
Write-Host "Now refresh your browser dashboard to see the alerts!" -ForegroundColor Yellow

