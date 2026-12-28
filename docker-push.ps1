
$ErrorActionPreference = "Stop"

$repo = "nishantsd1368/fastapi-jenkins-lab"
$tag = $env:IMAGE_TAG

function Invoke-Docker {
    param([string[]]$DockerArgs)

    & $env:DOCKER --config $env:DOCKER_CONFIG @DockerArgs

    if ($LASTEXITCODE -ne 0) {
        throw "Docker command failed: $($DockerArgs -join ' ')"
    }
}

try {
    Write-Host "Logging in to Docker Hub..."

    $env:DOCKERHUB_TOKEN |
        & $env:DOCKER --config $env:DOCKER_CONFIG login `
            --username $env:DOCKERHUB_USER `
            --password-stdin

    if ($LASTEXITCODE -ne 0) {
        throw "Docker Hub login failed."
    }

    Write-Host "Docker Hub login successful."

    Write-Host "Tagging versioned image..."
    Invoke-Docker @("tag", "fastapi-lab:$tag", "${repo}:$tag")

    Write-Host "Tagging latest image..."
    Invoke-Docker @("tag", "fastapi-lab:$tag", "${repo}:latest")

    Write-Host "Pushing versioned image..."
    Invoke-Docker @("push", "${repo}:$tag")

    Write-Host "Pushing latest image..."
    Invoke-Docker @("push", "${repo}:latest")

    Write-Host "Docker Hub image publishing completed successfully."
}
finally {
    Write-Host "Logging out from Docker Hub..."

    & $env:DOCKER --config $env:DOCKER_CONFIG logout

    Write-Host "Docker Hub logout completed."
}
