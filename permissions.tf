resource "google_project_iam_custom_role" "ff-byos-object-permissions" {
  role_id     = "firefliesai_gcp_byos_role_new"
  title       = "Fireflies AI BYOS Role New"
  description = "Fireflies AI BYOS Role"
  permissions = [
    "storage.objects.create",
    "storage.objects.delete",
    "storage.objects.get",
    "storage.objects.getIamPolicy",
    "storage.objects.list",
    "storage.objects.update"
  ]
}

resource "google_project_iam_custom_role" "bucket-permissions" {
  role_id     = "firefliesai_gcp_byos_bucket_role"
  title       = "Fireflies AI BYOS Bucket Role"
  description = "Fireflies AI BYOS Bucket Role"
  permissions = [
    "storage.buckets.list",
    "storage.buckets.get",
    "storage.buckets.getIamPolicy"
  ]
}


resource "google_project_iam_binding" "project" {
  project = var.project_id
  role    = resource.google_project_iam_custom_role.ff-byos-object-permissions.id

  members = [
    "serviceAccount:${var.service_account_email}",
  ]

  condition {
    title       = "limit_access_to_objects"
    # GCS checks storage.objects.list on the bucket itself, not on an object, so the bucket
    # resource has to match too; the other object permissions are checked on objects.
    description = "Limit object access to specific buckets"
    expression  = "resource.name == 'projects/_/buckets/${var.bucket_name}' || resource.name.startsWith('projects/_/buckets/${var.bucket_name}/objects/')"
  }
}

resource "google_project_iam_binding" "bucket" {
  project = var.project_id
  role    = resource.google_project_iam_custom_role.bucket-permissions.id

  members = [
    "serviceAccount:${var.service_account_email}",
  ]

  condition {
    title       = "read_bucket_metadata"
    description = "Read Bucket Metadata"
    expression  = "resource.name.startsWith('projects/_/buckets/')"
  }
}
# Read-only access to the tpuf/ managed folder that search.tf creates, so Fireflies can see
# that the Turbopuffer grant is in place and move the search index on its own. Only with
# enable_search, and only on this bucket's tpuf/ folder.
resource "google_project_iam_custom_role" "search-folder-read" {
  count       = var.enable_search ? 1 : 0
  role_id     = "firefliesai_gcp_byos_search_read_role"
  title       = "Fireflies AI BYOS Search Read Role"
  description = "Read the tpuf/ managed folder and its IAM policy"
  permissions = [
    "storage.managedFolders.get",
    "storage.managedFolders.getIamPolicy"
  ]
}

resource "google_project_iam_binding" "search-folder-read" {
  count   = var.enable_search ? 1 : 0
  project = var.project_id
  role    = resource.google_project_iam_custom_role.search-folder-read[0].id

  members = [
    "serviceAccount:${var.service_account_email}",
  ]

  condition {
    title       = "read_search_folder"
    description = "Only the tpuf/ managed folder of the Fireflies bucket"
    expression  = "resource.name.startsWith('projects/_/buckets/${var.bucket_name}/managedFolders/tpuf/')"
  }
}
