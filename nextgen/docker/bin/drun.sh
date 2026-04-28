#!/usr/bin/env bash
DOCKER_REGISTRY=${_id}.dkr.ecr.${_region}.amazonaws.com

IMG=$1
TAG=$2
SHELL=$3

docker run -u root -it --network=host --entrypoint=$SHELL $DOCKER_REGISTRY/$IMG:$TAG
