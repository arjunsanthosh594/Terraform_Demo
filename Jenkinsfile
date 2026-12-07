pipeline {

    agent any

    environment {
        AWS_DEFAULT_REGION = 'ap-south-1'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Terraform Init') {
            steps {
                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'aws-terraform-credentials'],
                    string(credentialsId: 'rds-db-password',
                           variable: 'TF_VAR_db_password')
                ]) {
                    sh 'terraform init'
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                sh 'terraform fmt -check -recursive'
                sh 'terraform validate'
            }
        }

        stage('Terraform Plan') {
            steps {
                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'aws-terraform-credentials'],
                    string(credentialsId: 'rds-db-password',
                           variable: 'TF_VAR_db_password')
                ]) {
                    sh 'terraform plan -out=tfplan'
                }
            }
        }

        stage('Approval') {
            steps {
                input message: 'Do you want to create AWS infrastructure?',
                      ok: 'Apply Terraform'
            }
        }

        stage('Terraform Apply') {
            steps {
                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'aws-terraform-credentials'],
                    string(credentialsId: 'rds-db-password',
                           variable: 'TF_VAR_db_password')
                ]) {
                    sh 'terraform apply -auto-approve tfplan'

                    script {
                        env.EC2_IP = sh(
                            script: 'terraform output -raw ec2_public_ip',
                            returnStdout: true
                        ).trim()
                    }
                }
            }
        }

        stage('Install Nginx and Deploy Website') {
            steps {
                sshagent(credentials: ['ec2-ssh-key']) {

                    sh '''
                        mkdir -p ~/.ssh
                        chmod 700 ~/.ssh

                        ssh-keyscan -H "$EC2_IP" >> ~/.ssh/known_hosts

                        ssh ubuntu@$EC2_IP "
                            sudo apt-get update &&
                            sudo apt-get install -y nginx rsync &&
                            sudo systemctl enable nginx &&
                            sudo systemctl start nginx
                        "

                        ssh ubuntu@$EC2_IP \
                            "mkdir -p /tmp/website"

                        rsync -avz --delete website/ \
                            ubuntu@$EC2_IP:/tmp/website/

                        ssh ubuntu@$EC2_IP "
                            sudo rsync -av --delete \
                            /tmp/website/ /var/www/html/ &&
                            sudo systemctl reload nginx
                        "
                    '''
                }
            }
        }

        stage('Deployment Complete') {
            steps {
                echo "Website deployed successfully!"
                echo "Website URL: http://${EC2_IP}"
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check Jenkins console output.'
        }

        always {
            sh 'rm -f tfplan'
        }
    }
}
