variable "project_id" {
  description = "GCP project that hosts everything."
  type        = string
}

variable "region" {
  description = "Region for Cloud Run and Artifact Registry."
  type        = string
  default     = "us-central1"
}

variable "github_owner" {
  description = "GitHub user or organization that owns the repository."
  type        = string
}

variable "github_repo" {
  description = "GitHub repository allowed to deploy through Workload Identity Federation."
  type        = string
}

variable "service_name" {
  description = "Cloud Run service name. It is part of the public URL."
  type        = string
}

variable "wif_pool_id" {
  description = "Workload Identity pool id. Deleted pools keep their id reserved for 30 days."
  type        = string
  default     = "github"
}
