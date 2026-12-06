#!/bin/bash
set -e
IMAGE=${IMAGE:-thirulok2001/dev}
TAG=${1:-latest}
docker pull $IMAGE:$TAG
docker rm -f devops-app 2>/dev/null || true
docker run -d --name devops-app -p 80:80 --restart always $IMAGE:$TAG
echo "Deployed $IMAGE:$TAG on port 80"