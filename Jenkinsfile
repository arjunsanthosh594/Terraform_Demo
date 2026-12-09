
pipeline {

    agent any

    options {
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
        timestamps()
    }

    parameters {
        choice(
            name: 'ACTION',
            choices: ['apply', 'destroy'],
            description: 'Select Terraform operation: apply or destroy'
        )
    }

    environment {
        AWS_DEFAULT_REGION = 'ap-south-1'
        TF_IN_AUTOMATION = 'true'
        TF_INPUT = 'false'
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
                     credentialsId: 'aws-terraform-credentials']
                ]) {
                    sh 'terraform init -input=false'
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

                    string(
                        credentialsId: 'rds-db-password',
                        variable: 'TF_VAR_db_password'
                    )
                ]) {

                    script {

                        if (params.ACTION == 'destroy') {

                            echo 'Preparing infrastructure destruction...'

                            def stateResources = sh(
                                script: 'terraform state list',
                                returnStdout: true
                            ).trim()

                            if (!stateResources) {
                                error(
                                    'Terraform state is empty. ' +
                                    'Verify or recover the correct state before destroying resources.'
                                )
                            }

                            echo "Managed resources:\n${stateResources}"

                            sh '''
                                terraform plan \
                                    -destroy \
                                    -input=false \
                                    -out=tfplan
                            '''

                        } else {

                            echo 'Preparing infrastructure creation or update...'

                            sh '''
                                terraform plan \
                                    -input=false \
                                    -out=tfplan
                            '''
                        }
                    }
                }
            }
        }

        stage('Approval') {
            steps {
                script {

                    if (params.ACTION == 'destroy') {

                        input(
                            message: 'WARNING: Do you want to destroy the Terraform-managed AWS infrastructure?',
                            ok: 'Destroy Infrastructure'
                        )

                    } else {

                        input(
                            message: 'Do you want to create or update AWS infrastructure?',
                            ok: 'Apply Terraform'
                        )
                    }
                }
            }
        }

        stage('Terraform Apply or Destroy') {
            steps {
                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'aws-terraform-credentials'],

                    string(
                        credentialsId: 'rds-db-password',
                        variable: 'TF_VAR_db_password'
                    )
                ]) {

                    script {

                        if (params.ACTION == 'destroy') {
                            echo 'Destroying AWS infrastructure...'
                        } else {
                            echo 'Creating or updating AWS infrastructure...'
                        }

                        sh 'terraform apply -input=false tfplan'
                    }
                }
            }
        }

        stage('Install Nginx and Deploy Website') {

            when {
                expression {
                    params.ACTION == 'apply'
                }
            }

            steps {

                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'aws-terraform-credentials']
                ]) {

                    sh 'terraform init -input=false'

                    script {

                        env.EC2_IP = sh(
                            script: 'terraform output -raw ec2_public_ip',
                            returnStdout: true
                        ).trim()

                        if (!env.EC2_IP) {
                            error('EC2 public IP address not found!')
                        }

                        echo "EC2 Public IP: ${env.EC2_IP}"
                    }
                }

                sshagent(credentials: ['ec2-ssh-key']) {

                    sh '''
                        set -eu

                        echo "Connecting to EC2: $EC2_IP"

                        if [ ! -f website/index.html ]; then
                            echo "ERROR: website/index.html not found!"
                            exit 1
                        fi

                        mkdir -p ~/.ssh
                        chmod 700 ~/.ssh

                        touch ~/.ssh/known_hosts
                        chmod 600 ~/.ssh/known_hosts

                        echo "Waiting for EC2 SSH service..."

                        READY=0

                        for i in $(seq 1 30); do

                            if ssh \
                                -o BatchMode=yes \
                                -o ConnectTimeout=5 \
                                -o StrictHostKeyChecking=accept-new \
                                ubuntu@"$EC2_IP" "echo SSH connected"
                            then
                                READY=1
                                break
                            fi

                            echo "Waiting for SSH... Attempt $i/30"
                            sleep 10

                        done

                        if [ "$READY" -ne 1 ]; then
                            echo "ERROR: Unable to connect to EC2!"
                            exit 1
                        fi

                        echo "Installing Nginx and Rsync..."

                        ssh ubuntu@"$EC2_IP" "
                            sudo cloud-init status --wait &&
                            sudo apt-get update &&
                            sudo apt-get install -y nginx rsync &&
                            sudo systemctl enable nginx &&
                            sudo systemctl start nginx
                        "

                        echo "Creating website directory..."

                        ssh ubuntu@"$EC2_IP" \
                            "mkdir -p /tmp/website"

                        echo "Uploading website files..."

                        rsync -avz --delete website/ \
                            ubuntu@"$EC2_IP":/tmp/website/

                        echo "Deploying website to Nginx..."

                        ssh ubuntu@"$EC2_IP" "
                            sudo rsync -av --delete \
                                /tmp/website/ /var/www/html/ &&
                            sudo nginx -t &&
                            sudo systemctl reload nginx
                        "

                        echo "Checking Nginx service..."

                        ssh ubuntu@"$EC2_IP" \
                            "sudo systemctl is-active nginx"

                        echo "Website deployment completed!"
                    '''
                }
            }
        }

        stage('Deployment Complete') {

            when {
                expression {
                    params.ACTION == 'apply'
                }
            }

            steps {
                echo '========================================'
                echo 'Website deployed successfully!'
                echo "EC2 Public IP: ${env.EC2_IP}"
                echo "Website URL: http://${env.EC2_IP}"
                echo '========================================'
            }
        }

        stage('Destroy Complete') {

            when {
                expression {
                    params.ACTION == 'destroy'
                }
            }

            steps {

                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'aws-terraform-credentials']
                ]) {

                    script {

                        def remainingResources = sh(
                            script: 'terraform state list',
                            returnStdout: true
                        ).trim()

                        if (remainingResources) {
                            error(
                                "Resources still remain in state:\n${remainingResources}"
                            )
                        }

                        echo '========================================'
                        echo 'Terraform destruction completed!'
                        echo 'No resources remain in Terraform state.'
                        echo '========================================'
                    }
                }
            }
        }
    }

    post {

        success {
            echo "Terraform ${params.ACTION} pipeline completed successfully!"
        }

        failure {
            echo "Terraform ${params.ACTION} pipeline failed."
            echo 'Check Jenkins console output for errors.'
        }

        aborted {
            echo 'Pipeline aborted by user.'
        }

        always {
            sh 'rm -f tfplan'
            echo 'Temporary Terraform plan file removed.'
        }
    }
}
