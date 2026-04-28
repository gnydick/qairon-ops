#!/usr/bin/env bash

ROLE_ARN=$1

eval $(aws sts assume-role --role-arn arn:aws:iam::291500716131:role/roomrec-20230919184243656500000001 --role-session-name "$(whoami)-dev" |
  jq -r '.Credentials|"export AWS_ACCESS_KEY_ID=\(.AccessKeyId | @sh);",
"export AWS_SECRET_ACCESS_KEY=\(.SecretAccessKey | @sh);",
"export AWS_SESSION_TOKEN=\(.SessionToken | @sh)"')
