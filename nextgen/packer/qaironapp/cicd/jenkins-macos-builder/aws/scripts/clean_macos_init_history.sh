#!/bin/bash

# clean the ec2-macos-init history in order to make instance from AMI as it were the first boot
# see https://github.com/aws/ec2-macos-init for details.
# TODO: research ec2-macos-init (https://github.com/aws/ec2-macos-init)
sudo /usr/local/bin/ec2-macos-init clean --all
