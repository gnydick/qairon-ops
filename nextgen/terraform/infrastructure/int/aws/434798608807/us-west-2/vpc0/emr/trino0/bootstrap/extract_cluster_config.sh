#!/bin/bash
set -x -e

# Variables
ID=${1}
S3_EMR_CONFIG=${2}
S3_DATA_BUCKET=${3}


IS_MASTER=false
if grep isMaster /mnt/var/lib/info/instance.json | grep true; then
  IS_MASTER=true
fi

if [ "$IS_MASTER" = true ]; then # Master node

  mkdir -p .emr/bin/

  # spark and hive configurations
  tar -czvf config.tar.gz /etc/hadoop/conf.empty /etc/hive/conf.dist /etc/spark/conf.dist /usr/share/aws/emr/emrfs/conf || exit 1
  tar -C .emr -zxf config.tar.gz
  rm config.tar.gz

  # EMR configuration
  cp /var/lib/instance-controller/extraInstanceData.json .emr/extraInstanceData.json || exit 1
  cp /var/lib/info/job-flow.json .emr/job-flow.json || exit 1
  cp /var/aws/emr/userData.json .emr/userData.json || exit 1


  ADDRESS=`cat .emr/extraInstanceData.json| jq '.candidates[0].privateDns' -r`
  JOB_FLOW_ID=`cat .emr/job-flow.json| jq ".jobFlowId" -r`
  # Cloud settings
  cat <<EOF > .emr/bin/imvu-aws-settings.sh
   export HIVE_ADDR=$ADDRESS:10000
   export S3_ADDR=s3://$S3_DATA_BUCKET
   export HDFS_S3A_ADDR=s3a://$S3_DATA_BUCKET
   export EMR_AWS_ID=$JOB_FLOW_ID
EOF

  # Hive CLI wrapper
  cat <<EOF > .emr/bin/hive_query
  #!/bin/bash
  source imvu-aws-settings.sh
  beeline --verbose=true --incremental=true -u jdbc:hive2://\$HIVE_ADDR -n hadoop -d org.apache.hive.jdbc.HiveDriver "\$@"
EOF

  tar -czf config.tar.gz .emr/*

  aws s3 cp config.tar.gz s3://$S3_EMR_CONFIG/$ID
fi