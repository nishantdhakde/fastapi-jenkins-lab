@'
$ErrorActionPreference = "Stop"

Write-Host "Waiting for FastAPI..."

$deadline = (Get-Date).AddSeconds(60)
$healthy = $false

do {
    try {
        $response = Invoke-RestMethod `
            -Uri "http://localhost:8000/health" `
            -TimeoutSec 3

        if ($response.status -eq "healthy") {
            $healthy = $true
            break
        }
    }
    catch {
        Start-Sleep -Seconds 2
    }
} while ((Get-Date) -lt $deadline)

if (-not $healthy) {
    throw "Health check failed: FastAPI did not become healthy."
}

Write-Host "Health check PASSED"

Write-Host "Testing multiplication endpoint..."

$result = Invoke-RestMethod `
    -Uri "http://localhost:8000/multiply?a=2&b=4"

Write-Host "Received result: $($result.result)"

if ($result.result -ne 8) {
    throw "Multiplication test FAILED. Expected 8, received $($result.result)"
}

Write-Host "Multiplication test PASSED"
Write-Host "All smoke tests PASSED"
'@ | Set-Content -Encoding utf8 .\smoke-test.ps1