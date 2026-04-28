#!/bin/bash
# once per instance
# https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ebs-initialize.html

# TODO: not working for a Mac, use dd instead
brew install fio
sudo fio --filename=/dev/xvdf --rw=read --bs=128k --iodepth=32 --ioengine=libaio --direct=1 --name=volume-initialize
