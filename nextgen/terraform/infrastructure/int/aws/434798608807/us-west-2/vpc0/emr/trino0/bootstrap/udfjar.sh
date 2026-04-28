#!/bin/sh -x
set -e

sudo mkdir -p /var/local/imvu/data-insights/lib/java/ && sudo chown -R hadoop:hadoop /var/local/imvu/
sudo mkdir -p /var/local/imvu/data-insights/lib/java/ && sudo chmod 0755 -R /var/local/imvu/
aws s3 cp s3://${runtime_bucket}/${tenant_key}/imvu_udf.jar /var/local/imvu/data-insights/lib/java
chmod 0755 -R /var/local/imvu/data-insights/lib/java/imvu_udf.jar
