output "bucket_name" {
  value       = google_storage_bucket.tfstate.name
  description = "Use this as the 'bucket' value in your main project's backend \"gcs\" block"
}

output "region" {
  value       = var.region
  description = "Region the bucket was created in"
}
