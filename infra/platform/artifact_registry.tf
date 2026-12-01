resource "google_artifact_registry_repository" "app" {
  location      = var.region
  repository_id = "vulnerable-app"
  format        = "DOCKER"
}
