# Release version: %--version--%

# Kubernetes parameters
namespace = 'pilot'
service_account = 'jobs-default'
k8s_config_path = '/usr/local/airflow/dags/kube_config.yaml'

# EMR parameters
emrIdP5 = "spark0"
emrIdP6 = "spark0"
emr_config_bucket = "emr-runtime-20231107202337882100000004/shared/int/aws/434798608807/us-west-2/vpc0/emr/default"
warehouse_bucket = "emr-data-20231108033559719200000001/shared/int/aws/434798608807/us-west-2/vpc0/emr/default/metastore0"

# ECR images
worker_ecr = "126252960572.dkr.ecr.us-west-2.amazonaws.com/data-jobs-worker:XXXX"
transient_emr_ecr = "434798608807.dkr.ecr.us-west-2.amazonaws.com/aws-emr-terraform:0.0.0-dummy"

# Dag config
schedule = None
email_notify = 'data-engineering@imvu.com'
email_alert = "data-ops-aws-int-alerts@imvu.com"
