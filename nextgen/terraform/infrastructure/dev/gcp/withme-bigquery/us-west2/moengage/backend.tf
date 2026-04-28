terraform {
  backend "gcs" {
    bucket  = "terraform-state-backend-qairon-bigquery-cloud_storage-bucket"
  }
}