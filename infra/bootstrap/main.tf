locals {
  apis = [
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "sts.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "serviceusage.googleapis.com",
    "storage.googleapis.com", # state bucket
  ]
}

# disable_on_destroy=false: destroying must not break anything else in the project.
resource "google_project_service" "apis" {
  for_each = toset(local.apis)

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# Remote state for infra/platform. This root keeps its own state locally.
resource "google_storage_bucket" "tfstate" {
  name     = "${var.project_id}-vwa-tfstate"
  location = var.region

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  # Lets `terraform destroy` remove the bucket with its state versions (disposable lab).
  force_destroy = true

  versioning {
    enabled = true
  }

  depends_on = [google_project_service.apis]
}
