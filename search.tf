resource "google_project_iam_member" "turbopuffer-search-objects" {
  project = var.project_id
  role    = "roles/storage.objectUser"
  member  = "serviceAccount:tpuf-fireflies-us-central1@turbopuffer.iam.gserviceaccount.com"

  condition {
    title       = "turbopuffer_search_objects"
    description = "Objects under tpuf/ in the Fireflies bucket"
    expression  = "resource.name.startsWith('projects/_/buckets/${var.bucket_name}/objects/tpuf/')"
  }
}

resource "google_project_iam_custom_role" "turbopuffer-search-bucket" {
  role_id     = "firefliesai_gcp_byos_search_bucket_role"
  title       = "Fireflies AI BYOS Search Bucket Role"
  description = "Fireflies AI BYOS Search Bucket Role"
  permissions = [
    "storage.buckets.get",
    "storage.objects.list"
  ]
}

resource "google_project_iam_member" "turbopuffer-search-bucket" {
  project = var.project_id
  role    = google_project_iam_custom_role.turbopuffer-search-bucket.id
  member  = "serviceAccount:tpuf-fireflies-us-central1@turbopuffer.iam.gserviceaccount.com"

  condition {
    title       = "turbopuffer_search_bucket"
    description = "The Fireflies bucket only"
    expression  = "resource.name == 'projects/_/buckets/${var.bucket_name}'"
  }
}
