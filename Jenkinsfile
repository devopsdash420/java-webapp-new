pipeline {
    agent any

    environment {
        IMAGE_NAME = 'kubedimuthu/javawebapp'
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
        stage('Docker Build') {
            steps {
                sh "docker build -t ${IMAGE_NAME}:${IMAGE_TAG} -t ${IMAGE_NAME}:latest ."
            }
        }
        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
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
        stage('Deploy to Kubernetes using Ansible') {
            steps {
                sh '''
                    ansible-playbook \
                        -i /opt/ansible/inventory \
                        ansible/deploy.yaml \
                        --private-key /var/lib/jenkins/.ssh/k8s_deploy_key \
                        -e "image_name=$IMAGE_NAME" \
                        -e "image_tag=$IMAGE_TAG"
                '''

            }
        }
        
    }
}
