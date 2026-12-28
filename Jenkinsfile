
pipeline {
    agent any

    triggers {
        pollSCM('H/5 * * * *')
    }

    environment {
        IMAGE_TAG = "${BUILD_NUMBER}"
        DOCKER = 'C:\\Users\\HP\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe'
        DOCKER_CONFIG = 'C:\\ProgramData\\Jenkins\\.jenkins\\docker-config'
        TRIVY = 'C:\\Users\\HP\\AppData\\Local\\Microsoft\\WinGet\\Packages\\AquaSecurity.Trivy_Microsoft.Winget.Source_8wekyb3d8bbwe\\trivy.exe'
        DOCKERHUB_REPO = 'nishantsd1368/fastapi-jenkins-lab'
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

                echo 'Running FastAPI smoke tests...'

                bat 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%WORKSPACE%\\smoke-test.ps1"'
            }
        }

        stage('Trivy Scan') {
            steps {
                echo 'Scanning Docker image for vulnerabilities...'
                bat '"%TRIVY%" image --timeout 15m --severity HIGH,CRITICAL --exit-code 0 fastapi-lab:%IMAGE_TAG%'
            }
        }

        stage('Docker Hub Push') {
            when {
                expression {
                    env.GIT_BRANCH == 'origin/main' ||
                    env.GIT_BRANCH == 'main'
                }
            }

            steps {
                echo 'Pushing Docker image to Docker Hub...'

                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    bat '''
                        @echo off

                        echo Logging in to Docker Hub...

                        powershell(
                            '''
                            $ErrorActionPreference = "Stop"

                            $env:DOCKERHUB_TOKEN |
                                & $env:DOCKER --config $env:DOCKER_CONFIG login `
                                    --username $env:DOCKERHUB_USER `
                                    --password-stdin

                            if ($LASTEXITCODE -ne 0) {
                                throw "Docker Hub login failed"
                            }
                            '''
                        )

                        if errorlevel 1 exit /b 1

                        echo Tagging Docker image...

                        "%DOCKER%" --config "%DOCKER_CONFIG%" tag fastapi-lab:%IMAGE_TAG% %DOCKERHUB_REPO%:%IMAGE_TAG%

                        if errorlevel 1 exit /b 1

                        "%DOCKER%" --config "%DOCKER_CONFIG%" tag fastapi-lab:%IMAGE_TAG% %DOCKERHUB_REPO%:latest

                        if errorlevel 1 exit /b 1

                        echo Pushing versioned image...

                        "%DOCKER%" --config "%DOCKER_CONFIG%" push %DOCKERHUB_REPO%:%IMAGE_TAG%

                        if errorlevel 1 exit /b 1

                        echo Pushing latest image...

                        "%DOCKER%" --config "%DOCKER_CONFIG%" push %DOCKERHUB_REPO%:latest

                        if errorlevel 1 exit /b 1

                        echo Logging out...

                        "%DOCKER%" --config "%DOCKER_CONFIG%" logout
                    '''
                }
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
