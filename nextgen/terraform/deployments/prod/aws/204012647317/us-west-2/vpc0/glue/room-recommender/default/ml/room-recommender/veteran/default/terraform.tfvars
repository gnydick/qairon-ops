org             = "imvu"
dept            = "di"
environment     = "prod"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"

execution_class = "STANDARD"
glue_version = "4.0"
max_retries = 0
number_of_workers = 2
timeout = 2880
worker_type = "G.1X"
command = "main.py"
bookmark_option = "job-bookmark-disable"
glue_type = "glueetl"
tfstate_region = "us-west-2"
