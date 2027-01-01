resource "google_service_account" "cloudrun_sa" {
  account_id   = "ticket-app-run-sa"
  display_name = "Cloud Run Service Account for ticket-app"
  project      = var.project_id
}

resource "google_project_iam_member" "cloudrun_pubsub_publisher" {
  project = var.project_id
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.cloudrun_sa.email}"
}

resource "google_project_iam_member" "cloudrun_secret_accessor" {
  project = var.project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${google_service_account.cloudrun_sa.email}"
}

resource "google_storage_bucket_iam_member" "cloudrun_gcs_object_admin" {
  bucket = var.bucket_name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.cloudrun_sa.email}"
}

output "cloudrun_service_account_email" {
  description = "Dedicated Service Account email for Cloud Run ticket-app"
  value       = google_service_account.cloudrun_sa.email
}
