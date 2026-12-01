# Remote state in the bucket created by infra/bootstrap:
#   terraform init -backend-config="bucket=<project_id>-vwa-tfstate"
terraform {
  backend "gcs" {
    prefix = "platform"
  }
}
