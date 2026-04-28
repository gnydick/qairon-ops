#!/bin/sh
sudo mkdir /mnt/opt
sudo chmod 777 /mnt/opt
sudo aws s3 cp s3://imvu-emr-config/mist/mist-1.1.2.tar.gz /mnt/opt/mist-1.1.2.tar.gz
sudo tar -xvzf /mnt/opt/mist-1.1.2.tar.gz -C /mnt/opt/
sudo aws s3 cp s3://imvu-emr-config/mist/mist_config.conf /mnt/opt/mist-1.1.2/configs/default.conf
sudo SPARK_HOME=/usr/lib/spark /mnt/opt/mist-1.1.2/bin/mist-master start --debug true & 
