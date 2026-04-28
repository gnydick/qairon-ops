# Release version: %--version--%

# Kubernetes parameters
namespace = "pilot"
k8s_config_path = '/usr/local/airflow/dags/kube_config.yaml'
sync_service_account = "seed-default"
repair_service_account = "repair-default"

# ECR images
worker_image = "126252960572.dkr.ecr.us-west-2.amazonaws.com/data-miscellaneous-worker:%--ecr-version--%"

# Dags schedule time
sync_hive_schedule = None
sync_input_schedule = None
repair_hive_schedule = None
dq_sync_hive_schedule = None
dq_repair_hive_schedule = None


# Buckets configurations
sync_config = {
    "src_dump_bucket": "imvu-data4dev-int",
    "dst_dump_bucket": "emr-data-20231108033559719200000001/shared/int/aws/434798608807/us-west-2/vpc0/emr/default/metastore0",
    "src_hive_bucket": "imvu-data4dev-int",
    "dst_hive_bucket": "emr-data-20231108033559719200000001/shared/int/aws/434798608807/us-west-2/vpc0/emr/default/metastore0",
    "src_events_bucket": "imvu-data4dev-int",
    "dst_events_bucket": "emr-data-20231108033559719200000001/shared/int/aws/434798608807/us-west-2/vpc0/emr/default/metastore0",
    "src_taxonomy_bucket": "imvu-data4dev-int",
    "dst_taxonomy_bucket": "emr-data-20231108033559719200000001/shared/int/aws/434798608807/us-west-2/vpc0/emr/default/metastore0",
    "src_uphold_bucket": "imvu-uphold-int",
    "dst_uphold_bucket": "emr-data-20231108033559719200000001/shared/int/aws/434798608807/us-west-2/vpc0/emr/default/metastore0/uphold",
    "log_bucket": "%--logs-location--%",
}

repair_config = {
    "emrConfigId": "spark0",
    "warehouseBucket": "emr-data-20231108033559719200000001/shared/int/aws/434798608807/us-west-2/vpc0/emr/default/metastore0",
    "emrConfigBucket": "emr-runtime-20231107202337882100000004/shared/int/aws/434798608807/us-west-2/vpc0/emr/default",
    "transientClusterImage": "434798608807.dkr.ecr.us-west-2.amazonaws.com/aws-emr-terraform:0.0.0-dummy",
}

dq_config = {
    "src_dump_bucket": "imvudata",
    "dst_dump_bucket": "imvu-dq",
    "src_hive_bucket": "imvudata",
    "dst_hive_bucket": "imvu-dq",
    "src_events_bucket": "imvudata",
    "dst_events_bucket": "imvu-dq",
    "src_taxonomy_bucket": "streaming-events-imvu",
    "dst_taxonomy_bucket": "imvu-dq",
    "src_uphold_bucket": "imvu-uphold-prod",
    "dst_uphold_bucket": "imvu-dq/uphold",
    "log_bucket": "imvu-dq/sync-logs",
}
