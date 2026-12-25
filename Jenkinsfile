
pipeline {
    agent any

    triggers {
        pollSCM('H/5 * * * *')
    }

    environment {
        IMAGE_TAG = "${BUILD_NUMBER}"
        DOCKER = 'C:\\Users\\HP\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe'
        DOCKER_CONFIG = 'C:\\Users\\HP\\.docker'
        TRIVY = 'C:\\Users\\HP\\AppData\\Local\\Microsoft\\WinGet\\Packages\\AquaSecurity.Trivy_Microsoft.Winget.Source_8wekyb3d8bbwe\\trivy.exe'
    }

    stages {
        stage('Build') {
            steps {
                echo 'Building FastAPI Docker image...'
                bat '"%DOCKER%" --config "%DOCKER_CONFIG%" compose build'
            }
        }

        stage('Test') {
            steps {
                echo 'Starting FastAPI container...'
                bat '"%DOCKER%" --config "%DOCKER_CONFIG%" compose up -d'

                bat '''
                powershell -NoProfile -ExecutionPolicy Bypass -Command "
                    $deadline = (Get-Date).AddSeconds(60)
                    $healthy = $false

                    do {
                        try {
                            $response = Invoke-RestMethod -Uri 'http://localhost:8000/health' -TimeoutSec 3
                            if ($response.status -eq 'healthy') {
                                $healthy = $true
                                break
                            }
                        } catch {}

                        Start-Sleep -Seconds 2
                    } while ((Get-Date) -lt $deadline)

                    if (-not $healthy) {
                        Write-Error 'Health check failed'
                        exit 1
                    }

                    Write-Host 'Health check passed'

                    $result = Invoke-RestMethod -Uri 'http://localhost:8000/multiply?a=2&b=4'

                    if ($result.result -ne 8) {
                        Write-Error 'Multiplication test failed'
                        exit 1
                    }

                    Write-Host 'Multiplication test passed'
                    Write-Host 'All smoke tests passed'
                "
                '''
            }
        }

        stage('Trivy Scan') {
            steps {
                echo 'Scanning Docker image for vulnerabilities...'
                bat '"%TRIVY%" image --severity HIGH,CRITICAL --exit-code 0 fastapi-lab:%IMAGE_TAG%'
            }
        }
    }

    post {
        always {
            echo 'Cleaning up containers...'
            bat '"%DOCKER%" --config "%DOCKER_CONFIG%" compose down'
        }

        success {
            echo 'FastAPI CI pipeline completed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check Console Output.'
        }
    }
}
