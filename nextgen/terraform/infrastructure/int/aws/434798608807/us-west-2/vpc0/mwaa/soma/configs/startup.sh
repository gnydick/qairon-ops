#!/bin/sh

echo " === Set Airflow Variables === "
export AIRFLOW_VAR_ENVIRONMENT=${environment}
echo " --- AWS Account --"
export AIRFLOW_VAR_AWS_ACCOUNT_ID=${account}
export AIRFLOW_VAR_AWS_REGION=${region}
echo " --- Notifications --"
export AIRFLOW_VAR_ALERT_EMAIL=${alert_email}
export AIRFLOW_VAR_INFO_EMAIL=${info_email}
export AIRFLOW_VAR_SLA_EMAILS=${sla_emails}
echo " --- Warehouse --- "
export AIRFLOW_VAR_DATA_S3_BUCKET=${data_bucket}
export AIRFLOW_VAR_SENSORS_S3_BUCKET=${sensors_bucket}
export AIRFLOW_VAR_SPARK_WAREHOUSE=${spark_warehouse}
echo " --- Infrastructure --- "
export AIRFLOW_VAR_ARTIFACTORY_URL=${artifactory_url}
export AIRFLOW_VAR_AWS_EKS_URL=${aws_eks_url}
export AIRFLOW_VAR_METASTORE_THRIFT_URL=${metastore_thrift_url}
export AIRFLOW_VAR_PROMETHEUS_URL=${prometheus_url}
export AIRFLOW_VAR_SPARK_EVENTLOG_DIR=${spark_eventlog}
