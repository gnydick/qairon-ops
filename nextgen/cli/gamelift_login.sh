#!/usr/bin/env bash

FAIL=0

if [ -z $1 ]; then
        FAIL=1
fi

if [ -z $2 ]; then
        FAIL=1
fi

if [[ "$FAIL" == 1 ]]; then
        echo "Usage: $0 <alias_name> <instance_id> [optional: -L <debugger_port>:localhost:<debugger_port>]"
        exit 255
fi

if [ -n $3 ]; then
  SSH_OPTIONS="${@:3}"
fi

export ALIAS_NAME=$1
export INSTANCE_ID=$2


export ALIAS_ID=$(aws gamelift list-aliases  | jq -r --arg alias_name $ALIAS_NAME  '.Aliases[]|select(.Name==$alias_name).AliasId')
export FLEET_ID=$(aws gamelift resolve-alias --alias-id $ALIAS_ID | jq -r .FleetId)
export SSH_KEY=$(mktemp /tmp/.ssh_key_${FLEET_ID}_${INSTANCE_ID}_XXXX)

eval $(aws gamelift get-instance-access --fleet-id ${FLEET_ID} --instance-id ${INSTANCE_ID} | \
   jq -r  '.InstanceAccess | "echo -e \(.Credentials.Secret |tojson) > $SSH_KEY;",
                  "export USER_NAME=\(.Credentials.UserName | @sh);",
                  "export IP_ADDR=\(.IpAddress | @sh)"')


## service owned by CloudFlare, should be stable
export MY_IP=$(curl -s ipv4.icanhazip.com)

chmod 600 $SSH_KEY
aws gamelift update-fleet-port-settings --fleet-id ${FLEET_ID} --inbound-permission-authorizations FromPort=22,ToPort=22,IpRange=${MY_IP}/32,Protocol=TCP

ssh -4 ${USER_NAME}@${IP_ADDR} -i $SSH_KEY $SSH_OPTIONS
rm $SSH_KEY