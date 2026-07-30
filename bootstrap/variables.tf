variable "project_id" {
  description = "Your GCP project ID (must already exist, billing enabled)"
  type        = string
}

variable "region" {
  description = "GCP region to create the state bucket in"
  type        = string
  default     = "us-central1"
}

variable "bucket_name" {
  description = "Globally unique GCS bucket name to store Terraform state in (e.g. devcloud-gcp-tfstate-2026)"
  type        = string
}
