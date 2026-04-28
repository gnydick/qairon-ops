#!/bin/bash
set -x

# Install collectd
sudo amazon-linux-extras install epel -y
sudo yum install -y collectd
sudo yum install -y jq

# Download and install the agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
sudo rpm -U ./amazon-cloudwatch-agent.rpm

## Assume role to talk to our gamelift
# retrieve credentials
#
#aws sts assume-role --role-arn ${role} --role-session-name setup-cloudwatch > creds.json
#
## process credentials
#eval $(cat creds.json | jq -r  '.Credentials|"export AWS_ACCESS_KEY_ID=\(.AccessKeyId | @sh);",
#"export AWS_SECRET_ACCESS_KEY=\(.SecretAccessKey | @sh);",
#"export AWS_SESSION_TOKEN=\(.SessionToken | @sh)"')
#
#


# Start the agent
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s -c file:/local/game/amazon-cloudwatch-agent.json
