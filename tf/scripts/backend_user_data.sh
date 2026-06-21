#!/bin/bash
yum update -y
yum install -y docker unzip

# Instalar Datadog Agent — la API key se inyecta desde Terraform
DD_AGENT_MAJOR_VERSION=7 DD_API_KEY='${datadog_api_key}' DD_SITE="datadoghq.eu" bash -c "$(curl -L https://s3.amazonaws.com/dd-agent/scripts/install_script.sh)"

service docker start

aws s3 cp s3://${s3_bucket}/backend.zip /home/ec2-user/backend.zip
unzip /home/ec2-user/backend.zip -d /home/ec2-user/

cd /home/ec2-user/backend
docker build -t lti-backend .
docker run -d -p 8080:8080 lti-backend

echo "Timestamp: ${timestamp}"
