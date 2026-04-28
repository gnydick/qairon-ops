#!/bin/bash

#set -x

target_user=$1

if [ -z "$target_user" ]; then
  echo "Error: User name should be specified"
  exit 1
fi

if ! id "$target_user" &>/dev/null; then
  echo "Error: no such user $target_user"
  exit 1
fi

current_user=$(whoami)
current_user_home=$(bash -c "cd ~$(printf %q "$current_user") && pwd")

# generate password
config_file="$current_user_home/${target_user}_config.json"
if [ ! -f "$config_file" ]; then
  config_file_data="{}"
else
  config_file_data=$(cat $config_file)
fi

current_password=$(echo $config_file_data | jq -r '.passwords | last | .pwd // empty')
new_password=$(pwgen -cnys -r \\\" 12)
# todo: research KMS to encrypt/decrypt
new_password_record='{"date":"'$(date "+%Y-%m-%d %H:%M:%S")'","pwd":"'$new_password'", "prev_pwd": "'$current_password'"}'

new_config_file_data=$(echo $config_file_data | jq '.passwords = .passwords[-4:] + ['"$new_password_record"']')

if [ $? -ne 0 ]; then
  exit 1
fi
echo $new_config_file_data > $config_file

target_user_home=$(bash -c "cd ~$(printf %q "$target_user") && pwd")

if [ -n "$current_password" ]; then
  sudo dscl . -passwd $target_user_home $current_password $new_password
# TODO: how to deal with user login keychain password
#  sudo security set-keychain-password $target_user_home/[path_to_keychain_keychain] -o $current_password -p $new_password
else
  sudo dscl . -passwd $target_user_home $new_password
#  sudo security set-keychain-password $target_user_home/[path_to_keychain_keychain] -p $new_password
fi

if [ $? -ne 0 ]; then
  echo "Unable to change user password. Rollback."
  echo $config_file_data > $config_file
  exit 1
fi

## update builder creds secret
AWS_TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
AWS_USER_DATA=$(curl -H "X-aws-ec2-metadata-token: $AWS_TOKEN" -v http://169.254.169.254/latest/user-data)

### get password
node_name=$(echo $AWS_USER_DATA | jq -r '.JENKINS_NODE_NAME')
secret_id="${node_name}-creds"
secret_data=$(aws secretsmanager get-secret-value --secret-id $secret_id | jq -r '.SecretString')
secret_data=$(echo $secret_data | jq -r ".${target_user}=\"$new_password\"")
aws secretsmanager put-secret-value --secret-id $secret_id --secret-string "$secret_data"

secret_data=$(aws secretsmanager get-secret-value --secret-id $secret_id | jq -r '.SecretString')

if [ $? -ne 0 ]; then
  echo "Unable to set secret value"
  exit 1
fi
