pipeline {
    agent any

    environment {
        DEV_REPO  = 'thirulok2001/dev'
        PROD_REPO = 'thirulok2001/prod'
    }

    stages {
        stage('Build') {
            steps {
                script {
                    env.TARGET_REPO = (env.BRANCH_NAME == 'master') ? env.PROD_REPO : env.DEV_REPO
                }
                sh 'IMAGE=$TARGET_REPO bash build.sh $BUILD_NUMBER'
                sh 'docker tag $TARGET_REPO:$BUILD_NUMBER $TARGET_REPO:latest'
            }
        }

        stage('Push') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DH_USER', passwordVariable: 'DH_PASS')]) {
                    sh 'echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin'
                    sh 'docker push $TARGET_REPO:$BUILD_NUMBER'
                    sh 'docker push $TARGET_REPO:latest'
                }
            }
        }

        stage('Deploy') {
            when { branch 'master' }
            steps {
                sh 'IMAGE=$TARGET_REPO bash deploy.sh $BUILD_NUMBER'
            }
        }
    }
}
