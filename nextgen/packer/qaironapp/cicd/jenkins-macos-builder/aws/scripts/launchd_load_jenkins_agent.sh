#!/bin/bash

### This script is intended for reloading com.qairon.automation.jenkins.agent service
### Should be started with super user privileges

service_id=com.qairon.automation.jenkins.agent
service_plist_path=/Library/LaunchDaemons/${service_id}.plist

service_loaded=$(launchctl list | grep $service_id)
if [[ $service_loaded ]]; then
  echo "unload service $service_id"
  launchctl unload $service_plist_path
fi

echo "load service $service_id"
launchctl load -w $service_plist_path
