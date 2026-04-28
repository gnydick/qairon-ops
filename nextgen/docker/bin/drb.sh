#!/usr/bin/env bash

IMG=$1

DOCKER_REGISTRY=${_id}.dkr.ecr.${_region}.amazonaws.com
docker build -t $DOCKER_REGISTRY/$IMG:$(cat defs/$IMG/.version) defs/$IMG
