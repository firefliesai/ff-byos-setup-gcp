terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
      version = "5.45.2"
    }
  }
}

provider "google" {
  credentials = file(var.credentails_file)
  project = var.project_id
  region  = "us-central1"
  zone    = "us-central1-c"
}
