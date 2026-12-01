output "tfstate_bucket" {
  description = "Bucket that stores the remote state of infra/platform."
  value       = google_storage_bucket.tfstate.name
}
