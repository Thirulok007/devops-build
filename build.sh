#!/bin/bash
set -e
IMAGE=${IMAGE:-thirulok2001/dev}
TAG=${1:-latest}
docker build -t $IMAGE:$TAG .
echo "Built $IMAGE:$TAG"