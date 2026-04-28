#!/bin/bash

set -eux -o pipefail

trap 'catch $? $LINENO' ERR

catch() {
  echo ""
  echo "ERROR CAUGHT!"
  echo ""

  echo "Error code $1 occurred on line $2"
  echo ""
  exit $1
}

## Set default values for environment variables here.
## Either PreUserdata or custom-pre will be able to overwrite these defaults
# Remove invalid hostname chars
export HOSTNAME="$(echo "${Prefix}${Environment}-commit" | tr _ -)"
export RESTORED_FROM_SNAPSHOT=false
# leaving SWARM_IP as an empty string for now because the userdata in the AMI expects the variable to be set to something
export SWARM_IP="${SwarmIP}"
export DEPOT_CONTENT_SNAPSHOT=${DepotContentSnapshotID}
export AWS_REGION=$(curl --silent http://169.254.169.254/latest/dynamic/instance-identity/document  | jq -r .region)
export SNS_ALERT_TOPIC_ARN=${SNSAlertTopicARN}
export P4D_AUTH_ID=${P4DAuthID}
export CASE_SENSITIVITY=${CaseSensitivity}
export DEPOT_DEVICE="${DepotDevice}"
export LOG_DEVICE="${LogDevice}"
export METADATA_DEVICE="${MetadataDevice}"

${PreUserData}
run-parts /home/perforce/.userdata/custom-pre/

run-parts /home/perforce/.userdata/default/

${PostUserData}
run-parts /home/perforce/.userdata/custom-post/

# Make XFS filesystems from devices.
sudo mkfs -xfs "$DEPOT_DEVICE"
sudo mkfs -xfs "$LOG_DEVICE"
sudo mkfs -xfs "$METADATA_DEVICE"

# Append entries to /etc/fstab for UUIDs of /hx{metadata,depots,logs}.
sudo mkfs -xfs "$DEPOT_DEVICE"
UUID=$(sudo blkid "$METADATA_DEVICE" | cut -d '"' -f 2)
sudo echo UUID="$UUID" /hxmetadata xfs defaults 0 0 | tee -a /etc/fstab
UUID=$(sudo blkid "$DEPOT_DEVICE" | cut -d '"' -f 2)
sudo echo UUID="$UUID" /hxdepots xfs defaults 0 0 | tee -a /etc/fstab
UUID=$(sudo blkid "$LOG_DEVICE" | cut -d '"' -f 2)
sudo echo UUID="$UUID" /hxlogs xfs defaults 0 0 | tee -a /etc/fstab
sudo mount -a

# Download, configure, and execute Helix Installer.
sudo mkdir -p /hxdepots/reset
cd /hxdepots/reset
curl -k -s -O https://swarm.workshop.perforce.com/download/guest/perforce_software/helix-installer/main/src/reset_sdp.sh
sudo chmod +x reset_sdp.sh
sudo ./reset_sdp.sh -C | tee settings.cfg

# Convert $CASE_SENSITIVITY value to format needed.
case "$${CASE_SENSITIVITY,,}" in
   (sen*) value=1;;
   (1*) value=1;;
   (*) value=0;;
esac

# Change case sensitivity to desired value.
sudo sed -iE "s|^CaseSensitive=.*|CaseSensitive=$value|g" settings.cfg
sudo ./reset_sdp.sh -c settings.cfg -no_sd 2>&1 | tee log.reset_sdp.txt