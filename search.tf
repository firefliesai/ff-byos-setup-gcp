resource "google_storage_managed_folder" "turbopuffer-search" {
  count         = var.enable_search ? 1 : 0
  bucket        = google_storage_bucket.fireflies-ai-gcp-byos-bucket.name
  name          = "tpuf/"
  force_destroy = true
}

resource "google_storage_managed_folder_iam_member" "turbopuffer-search" {
  count          = var.enable_search ? 1 : 0
  bucket         = google_storage_managed_folder.turbopuffer-search[0].bucket
  managed_folder = google_storage_managed_folder.turbopuffer-search[0].name
  role           = "roles/storage.objectUser"
  member         = "serviceAccount:${var.turbopuffer_service_account_email}"
}
