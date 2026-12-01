# The app is vulnerable on purpose, so its runtime identity has NO roles at all.
resource "google_service_account" "runtime" {
  account_id   = "vwa-runtime"
  display_name = "VWA runtime (sin roles)"
}

resource "google_service_account" "deployer" {
  account_id   = "vwa-deployer"
  display_name = "VWA GitHub deployer"
}

resource "google_project_iam_member" "deployer_run_admin" {
  project = var.project_id
  role    = "roles/run.admin"
  member  = "serviceAccount:${google_service_account.deployer.email}"
}

resource "google_artifact_registry_repository_iam_member" "deployer_pushes_images" {
  location   = google_artifact_registry_repository.app.location
  repository = google_artifact_registry_repository.app.name
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.deployer.email}"
}

resource "google_service_account_iam_member" "deployer_acts_as_runtime" {
  service_account_id = google_service_account.runtime.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.deployer.email}"
}
