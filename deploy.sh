#!/bin/bash

# Variables
KEY_PATH=~/.ssh/cloud_deployment_jessica_tsolova.pem
EC2_HOST=ec2-user@18.132.195.136
REMOTE_DIR=/home/ec2-user/message-server

echo "> Uploading files to EC2"
scp -i $KEY_PATH app.py requirements.txt Dockerfile $EC2_HOST:$REMOTE_DIR

echo "> Connecting to EC2 and deploying"

ssh -i $KEY_PATH $EC2_HOST << 'EOF'

cd message-server

echo "> Building Docker image"
docker build -t message-server .

echo "> Stopping existing container if running"
docker stop message-server || true
docker rm message-server || true

echo "> Checking if port 5002 is in use"

CONTAINER_ID=$(docker ps -q --filter "publish=5002")

if [ ! -z "$CONTAINER_ID" ]; then
  echo "Port 5002 is used by container $CONTAINER_ID — stopping it"
  docker stop $CONTAINER_ID
  docker rm $CONTAINER_ID
fi

echo "> Starting new container"

docker run -d \
  --name message-server \
  -p 5002:5002 \
  -e APP_ENV=PRODUCTION \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=ParolazaRDS123 \
  -e POSTGRES_HOST=jessica-message-server-db.cvruukypsgyb.eu-west-2.rds.amazonaws.com \
  -e POSTGRES_DB=postgres \
  message-server

EOF

echo "✅ Deployment complete! Visit: http://18.132.195.136:5002"