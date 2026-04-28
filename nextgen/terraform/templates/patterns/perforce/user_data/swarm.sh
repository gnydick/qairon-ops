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

export HOST=$(echo "${Prefix}${Environment}-swarm-p4" | tr _ -)
hostname "$HOST"

export PATH=$PATH:/p4/common/bin/

# During Swarm installation this file gets populated with this servers  hostname
# /p4/common/etc/swarm-cron-hosts.conf
# To work around  this issue I am adding the ServerID into /etc/hosts
echo "127.0.0.1  $HOST" >>/etc/hosts

SWARM_PRIVATE_IP_ADDRESS="$(ifconfig | grep -Eo 'inet (addr:)?[0-9]{,3}\.[0-9]{,3}\.[0-9]{,3}\.[0-9]{,3}' | grep -v 127.0.0.1)"
SWARM_PUBLIC_IP_ADDRESS="${SwarmPublicIpAddress}"

# by the time swarm comes up we know P4D is up.  Generate a P4D ticket  so that pre/post userdata can run p4 commands
export P4PORT="ssl:${PerforceMasterIP}:1666"

export P4USER="perforce"
export P4TRUST=/root/.p4trust
export P4TICKETS=/root/.p4tickets

/p4/common/bin/p4 trust -y -f

export SWARM_INSTANCE_ID=$(curl http://169.254.169.254/latest/meta-data/instance-id)
export SWARM_USER="swarm"
export SWARM_GROUP="swarm"

export SWARM_PORT="80"
export P4D_SUPER_USER="perforce"
export P4D_HOST="\
            ssl:${PerforceMasterIP}"
export P4D_PORT="1666"
export SWARM_EMAIL_HOST="\
            localhost"
export SWARM_ADDITIONAL_ARGS=""

# the default is to  expect the perforce password in helix core to be the instance ID
#  We must set this environment variable before PreUserData to a user has  the opportunity to overwrite it before we use it
export P4D_SUPER_USER_PASSWORD="${PerforceMasterRootPassword}"

${PreUserData}

export P4PASSWD=$(echo "$P4D_SUPER_USER_PASSWORD" | /p4/common/bin/p4 login -a -p | grep -v "Enter")

mkdir -p /tmp/depots/
cd /tmp/depots/

cat <<EOT >/tmp/swarm-client.cfg
Client: swarm
Owner:  perforce

Description: Created by perforce.
Root:   /tmp/depots/esp-config
Options:        noallwrite noclobber nocompress unlocked nomodtime normdir
SubmitOptions:  submitunchanged
LineEnd:        local
View:     //esp-config/... //swarm/...
EOT

cat /tmp/swarm-client.cfg | /p4/common/bin/p4 client -i

export P4CLIENT="swarm"

/p4/common/bin/p4 sync -f
export SWARM_TOKEN=$(cat /tmp/depots/esp-config/swarm.token)
export SWARM_ADMIN_PASSWORD="$(cat /tmp/depots/esp-config/swarm.password)"

_USERS=$(p4 users -a)

if [[ $_USERS == *"Swarm Admin"* ]]; then
  echo "Swarm user exists...this is a restore from backup"
  /p4/common/swarm/sbin/configure-swarm.sh --extensions --non-interactive --swarm-host $SWARM_PRIVATE_IP_ADDRESS --swarm-port $SWARM_PORT --create-group $SWARM_GROUP --swarm-user $SWARM_USER --swarm-passwd $SWARM_ADMIN_PASSWORD --super-user $P4D_SUPER_USER --super-passwd $P4D_SUPER_USER_PASSWORD --p4port $P4D_HOST:$P4D_PORT --email-host $SWARM_EMAIL_HOST $SWARM_ADDITIONAL_ARGS
else
  echo "Swarm user does not exist, creating  Swarm user during Swarm installation..."
  /p4/common/swarm/sbin/configure-swarm.sh --extensions --non-interactive --swarm-host $SWARM_PRIVATE_IP_ADDRESS --swarm-port $SWARM_PORT --create swarm --create-group $SWARM_GROUP --swarm-user $SWARM_USER --swarm-passwd $SWARM_ADMIN_PASSWORD --super-user $P4D_SUPER_USER --super-passwd $P4D_SUPER_USER_PASSWORD --p4port $P4D_HOST:$P4D_PORT --email-host $SWARM_EMAIL_HOST $SWARM_ADDITIONAL_ARGS
fi

# The extension  installation defaults to secure mode which we must diable because we  do not have a valid certificate
p4 extension --configure Perforce::helix-swarm -o | sed "s/Swarm-Secure:.*/Swarm-Secure: false/g" | p4 extension --configure Perforce::helix-swarm -i

${PostUserData}

/p4/common/bin/p4 -p "ssl:${PerforceMasterIP}:1666" property -a -n P4.Swarm.URL -v "http://$SWARM_PUBLIC_IP_ADDRESS"


