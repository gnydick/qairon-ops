output "bucket_name" {
  description = "The name of the bucket."
  value       = google_storage_bucket.bucket.id
}

output "bucket_self_link" {
  description = "The self-link of the bucket"
  value       = google_storage_bucket.bucket.self_link
}

output "bucket_url" {
  description = "The bucket url"
  value       = google_storage_bucket.bucket.url
}