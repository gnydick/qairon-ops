#!/bin/bash
set -x -e

REGION=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone | sed 's/\(.*\)[a-z]/\1/')
echo "$REGION" >/tmp/aws-region

cd /home/hadoop
aws s3 cp s3://imvu-emr-config/trino_cloudwatch.sh .
chmod +x trino_cloudwatch.sh

sudo aws s3 cp s3://imvu-emr-config/trino_configure_jmx.sh /home/hadoop/trino_configure_jmx.sh
sudo chmod +x trino_configure_jmx.sh
sudo /bin/bash /home/hadoop/trino_configure_jmx.sh

echo '* * * * * sudo /bin/bash -l -c "/home/hadoop/trino_cloudwatch.sh; sleep 30; /home/hadoop/trino_cloudwatch.sh"' >crontab.txt

crontab crontab.txt

