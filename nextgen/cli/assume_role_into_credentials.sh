#!/usr/bin/env bash


TOOLBELT_PATH=$1
ROLE_ARN=$2
PROFILE=${3:-default}
CREDS_FILE=${4:-~/.aws/credentials}

MESSAGE="Usage: you must supply a toolbelt path, a role_arn and optionally a profile name and credential file location"

if [[ -z $TOOLBELT_PATH ]] || [[ -z $ROLE_ARN ]]; then
  echo $MESSAGE
  exit 255
fi

if [[ -n $3 ]] && [[ -z $4 ]] ; then
  echo $MESSAGE
  echo "You only supplied one of 'profile name and credential file location'"
  exit 255
fi

(echo "[${PROFILE}]" && echo "region=us-west-2" &&
direnv exec $TOOLBELT_PATH aws sts assume-role --role-arn $ROLE_ARN \
--role-session-name "$(whoami)-dev" | \
jq -r  '.Credentials|"aws_access_key_id=\(.AccessKeyId)",
"aws_secret_access_key=\(.SecretAccessKey)",
"aws_session_token=\(.SessionToken)"') > $CREDS_FILE