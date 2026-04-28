org             = "imvu"
dept            = "de"
environment     = "int"
role            = "mwaa"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"



name = "soma"

dag_s3_path = "dags/"
webserver_access_mode = "PRIVATE_ONLY"

environment_class = "mw1.small"
airflow_version = "2.4.3"
weekly_maintenance_window_start = "SUN:23:00"
schedulers = 2
requirements_s3_path = "requirements/"
min_workers = 1
max_workers = 5

# mwaa variables
alert_email = "data-ops-aws-int-alerts@imvu.com"
info_email  = ""
sla_emails  = "[]"

artifactory_url = "artifactory.data.imvu.com"
eks_url = "k8s://https://172.20.0.1:443"
prometheus_url = "http://vpnprometheus.data-int.imvu.com"
metastore_thrift_url = "thrift://presto.data-int.imvu.com:9083"
