output "project_id" {
  value = var.project_id
}

output "artifact_registry_url" {
  value = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.docker_repo.repository_id}"
}

output "pubsub_topic_name" {
  value = google_pubsub_topic.ticket_events.name
}

output "pubsub_test_subscription" {
  value = google_pubsub_subscription.ticket_events_test_sub.name
}

output "storage_bucket_name" {
  value = google_storage_bucket.ticket_images.name
}
