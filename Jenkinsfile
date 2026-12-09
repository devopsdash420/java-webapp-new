pipeline {
    agent any

    environment {
        DOCKERHUB_USER = 'kubedimuthu'
        IMAGE_NAME = "${DOCKERHUB_USER}/javawebapp"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
    }


    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out source code from Git repository...'
                checkout scm
            }
        }
        stage('Build and test') {
            steps {
                echo 'Bulding and testing the application...'
                sh '''
                    chmod +x mvnw
                    ./mvnw clean install
                '''
            }
            post {
                always {
                    junit allowEmptyResults: true,
                    testResults: 'target/surefire-reports/*.xml'
                }
            }
        }
    
        stage('Archiving artifacts') {
            steps {
                echo 'Archiving genarated JAR..'
                archiveArtifacts artifacts: 'target/*.jar',
                fingerprint: true

            }
        }
        stage('Sonarqube Analysis') {
            steps {
                echo 'Start Sonarqube Analysis...'

                withSonarQubeEnv('SonarQube') {
                  sh './mvnw -e sonar:sonar'     
                }
            }
        }
        stage('Quality Gate') {
            steps {
                echo 'Waiting for SonarQube Quality Gate result...'

                timeout(time: 1, unit: 'HOURS') {
                    waitForQualityGate abortPipeline: true
                    echo 'SonarQube Quality Gate passed!'
                    }
                    
                }
            }
        }
        stage('Docker Build') {
            steps {
                sh "docker build -t ${IMAGE_NAME}:${IMAGE_TAG} -t ${IMAGE_NAME}:latest ."
            }
        }
        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsID: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_TOKEN'
                    )]) {
                    sh '''
                        echo "$DOCKER_TOKEN" | docker login -u "$DOCKER_USER" --password-stdin
                        docker push "${IMAGE_NAME}:${IMAGE_TAG}"
                        docker push "${IMAGE_NAME}:latest"

                        docker logout
                    '''
                }
            }
        }
        
    post {
        success {
            echo 'Pipeline compleated successfully!'
        }
        failure {
            echo 'Pipeline failed!. Check the console output'
        }
        always {
            echo 'Pipeline execution completed.'
        }
    }
}