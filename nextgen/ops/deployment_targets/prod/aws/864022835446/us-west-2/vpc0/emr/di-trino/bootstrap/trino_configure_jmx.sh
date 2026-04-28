#!/bin/bash

sudo touch /etc/trino/conf/catalog/jmx.properties

sudo echo 'connector.name=jmx' | sudo tee -a /etc/trino/conf/catalog/jmx.properties
sudo echo 'jmx.dump-tables=java.lang:type=Runtime,trino.execution.scheduler:name=NodeScheduler' | sudo tee -a /etc/trino/conf/catalog/jmx.properties
sudo echo 'jmx.dump-period=10s' | sudo tee -a /etc/trino/conf/catalog/jmx.properties
sudo echo 'jmx.max-entries=86400' | sudo tee -a /etc/trino/conf/catalog/jmx.properties

sudo systemctl stop trino-server
sudo systemctl start trino-server

exit 0