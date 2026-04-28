#!/bin/bash
set -x


IP=$(ip addr show dev eth0 scope global | grep 'inet ' | awk '{print $2}' | cut -d '/' -f 1)

sudo aws s3 cp s3://$${1}/$${2}/datadog.yaml /etc/datadog-agent/datadog.yaml
sudo aws s3 cp s3://$${1}/$${2}/yarn.yaml /etc/datadog-agent/conf.d/yarn.d/conf.yaml
sudo sed -i "s/%--host--%/$IP/" /etc/datadog-agent/conf.d/yarn.d/conf.yaml


sudo systemctl start datadog-agent.service
