pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Verify Repository') {
            steps {
                bat 'git log -1 --oneline'
                bat 'dir'
            }
        }
    }
}