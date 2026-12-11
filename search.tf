resource "google_storage_managed_folder" "turbopuffer-search" {
  bucket = var.bucket_name
  name   = "tpuf/"
}

resource "google_storage_managed_folder_iam_member" "turbopuffer-search" {
  bucket         = google_storage_managed_folder.turbopuffer-search.bucket
  managed_folder = google_storage_managed_folder.turbopuffer-search.name
  role           = "roles/storage.objectUser"
  member         = "serviceAccount:tpuf-fireflies-us-central1@turbopuffer.iam.gserviceaccount.com"
}
