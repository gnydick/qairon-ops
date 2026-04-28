#!/bin/bash
set -x -e


IS_MASTER=false
if grep isMaster /mnt/var/lib/info/instance.json | grep true; then
  IS_MASTER=true
fi

if [ "$IS_MASTER" = true ]; then # Master node

  mkdir -p .emr/bin/

  # spark and hive configurations
  tar -czvf config.tar.gz /etc/hadoop/conf.empty /etc/hive/conf.dist /etc/spark/conf.dist /usr/share/aws/emr/emrfs/conf /etc/hudi/conf.dist || exit 1
  tar -C .emr -zxf config.tar.gz
  rm config.tar.gz

  # EMR configuration
  cp /var/lib/instance-controller/extraInstanceData.json .emr/extraInstanceData.json || exit 1
  cp /var/lib/info/job-flow.json .emr/job-flow.json || exit 1
  cp /var/aws/emr/userData.json .emr/userData.json || exit 1

  # Cloud settings
  MASTER_NODE_ADDR=`cat .emr/extraInstanceData.json| jq '.candidates[0].privateDns' -r`
  EMR_ID=`cat .emr/job-flow.json| jq ".jobFlowId" -r`
  cat <<EOF > .emr/bin/imvu-aws-settings.sh
   export HIVE_ADDR=$MASTER_NODE_ADDR:${hive2_jdbc_port}
   export S3_ADDR=s3://${hive_warehouse_bucket}
   export HDFS_S3A_ADDR=s3a://${hive_warehouse_bucket}
   export EMR_AWS_ID=$EMR_ID
EOF

  # Hive CLI wrapper
  cat <<EOF > .emr/bin/hive_query
  #!/bin/bash
  source imvu-aws-settings.sh
  beeline --verbose=true --incremental=true -u jdbc:hive2://\$HIVE_ADDR -n hadoop -d org.apache.hive.jdbc.HiveDriver "\$@"
EOF

  tar -czf config.tar.gz .emr/*

  aws s3 cp config.tar.gz s3://${runtime_bucket}/${tenant_key}
fi
