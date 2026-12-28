
$ErrorActionPreference = "Stop"

Write-Host "Authenticating with Docker Hub..."

$env:DOCKERHUB_TOKEN |
    & $env:DOCKER --config $env:DOCKER_CONFIG login `
        --username $env:DOCKERHUB_USER `
        --password-stdin

if ($LASTEXITCODE -ne 0) {
    throw "Docker Hub authentication failed."
}

Write-Host "Docker Hub login successful."
