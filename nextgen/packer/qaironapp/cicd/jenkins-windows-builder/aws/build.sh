#!/bin/bash

set -x

packer init aws
packer build aws

# gpu radeon
# packer build -var "aws_instance_type=g4ad.2xlarge" aws