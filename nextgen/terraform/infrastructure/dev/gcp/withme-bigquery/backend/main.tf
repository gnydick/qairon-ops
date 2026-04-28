provider "google" {
  region = var.provider_region
  project = "qairon-bigquery"
}

# https://www.terraform.io/language/settings/backends/gcs
# backend with gcloud supports state locking
module "tfstate_gcloud_bucket" {
  source        = "../../../../../templates/modules/gcp/cloud_storage_bucket"
  bucket_prefix = "terraform-state-backend-qairon-bigquery"
  tags          = local.global_tags
  versioning    = true
}