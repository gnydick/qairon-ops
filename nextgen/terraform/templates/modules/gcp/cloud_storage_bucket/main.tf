locals {
  bucket = "${var.bucket_prefix}-cloud_storage-bucket"
  logging_bucket = "${var.bucket_prefix}-logging-cloud_storage-bucket"
}

resource "google_storage_bucket" "bucket" {
  name          = local.bucket
  location      = "US"
  versioning {
    enabled = var.versioning
  }
}

