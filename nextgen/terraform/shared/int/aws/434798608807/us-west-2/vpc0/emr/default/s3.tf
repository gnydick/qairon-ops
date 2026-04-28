module "s3_warehouse" {
  source            = "../../../../../../../../templates/modules/aws/uber_s3"
  bucket_prefix     = "imvu-datawarehouse"
  sse_algorithm     = "AES256"
  tags              = {}
  bucket_owner_role = ""
  kms_arn           = ""
  owned             = false
  access_logging    = false
  versioning        = false
}
module "s3_data" {
  source            = "../../../../../../../../templates/modules/aws/uber_s3"
  bucket_prefix     = "emr-data"
  sse_algorithm     = "AES256"
  tags              = {}
  bucket_owner_role = ""
  kms_arn           = ""
  owned             = false
  access_logging    = false
  versioning        = false
}
module "s3_runtime_storage" {
  source            = "../../../../../../../../templates/modules/aws/uber_s3"
  bucket_prefix     = "emr-runtime"
  bucket_owner_role = element(tolist(data.aws_iam_roles.power-users.arns), 0)
  sse_algorithm     = "AES256"
  tags              = {}
  kms_arn           = ""
  owned             = false
  access_logging    = true
  versioning        = true

}
module "s3_log_storage" {
  source            = "../../../../../../../../templates/modules/aws/uber_s3"
  bucket_prefix     = "emr-logs"
  sse_algorithm     = "AES256"
  tags              = {}
  bucket_owner_role = ""
  kms_arn           = ""
  owned             = false
  access_logging    = false
  versioning        = false
}
