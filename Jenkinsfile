pipeline {
    agent any

    stages {
        stage ('Checkout') {
            steps {
                echo 'Checking out source code from Git repository...'
                checkout scm
            }
        }
        stage ('Build and test') {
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
                  sh './mvnw sonar:sonar'     
                }
            }
        }
        stage('Quality Gate') {
            steps {
                echo 'Waiting for SonarQube Quality Gate result...'

                timeout(time: 5, unit: 'MINUTES') {
                    script {
                        def qualitygate = waitForQualityGate

                        if (qualitygate.status != 'OK') {
                            error "Qulity gate failed: ${qualitygate.status}"
                        } 

                        echo 'SonarQube Quality Gate passed!'
                    }
                    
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