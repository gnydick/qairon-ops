org = "qairon"
dept = "services"
environment = "infra"
role = "automation"
config = "default"
region = "us-west-2"
provider_region = "us-west-2"
tfstate_region = "us-west-2"
azs = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]

ro_principal_identifiers = [
  "arn:aws:iam::417738154227:role/xaccount-eks-ci", #"int":
  "arn:aws:iam::702861675511:role/xaccount-eks-ci", # "dev"
  "arn:aws:iam::923799771136:role/xaccount-eks-ci", # "prod"
  "arn:aws:iam::132868707156:role/xaccount-eks-ci",# "perf"
]
nlb_arn = "arn:aws:elasticloadbalancing:us-west-2:126252960572:loadbalancer/net/k8s-qaironau-qaironde-b4004d9978/d0fed45bee657f44"

endpoint_service_principals = [
  "arn:aws:iam::417738154227:root",
  "arn:aws:iam::702861675511:root",
  "arn:aws:iam::923799771136:root",
  "arn:aws:iam::132868707156:root",
  "arn:aws:iam::126252960572:root",
  "arn:aws:iam::407733091588:root",
  "arn:aws:iam::864022835446:root",
  "arn:aws:iam::434798608807:root",
  "arn:aws:iam::555961717194:root"
]


rds_names = ["infra0", "infra0-blue", "infra0-green"]
aurora_engine = "aurora-postgresql"
aurora_engine_version = "12.12"
aurora_instance_type = "db.t3.large"
aurora_replica_count = 4
rds_param_group_name = "default.aurora-postgresql12"
rds_cluster_param_group_name = "default.aurora-postgresql12"
enabled_cloudwatch_logs_exports = ["postgresql"]
rds_port = 5432
serviceaccount = "system:serviceaccount:qairon-automation:qairon-default"
