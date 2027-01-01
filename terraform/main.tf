terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  required_apis = toset([
    "run.googleapis.com",
    "cloudbuild.googleapis.com",
    "artifactregistry.googleapis.com",
    "pubsub.googleapis.com",
    "cloudfunctions.googleapis.com",
    "storage.googleapis.com",
    "secretmanager.googleapis.com",
    "monitoring.googleapis.com",
    "compute.googleapis.com",
  ])
}

resource "google_project_service" "apis" {
  for_each           = local.required_apis
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_artifact_registry_repository" "docker_repo" {
  project       = var.project_id
  location      = var.region
  repository_id = var.artifact_repo_name
  description   = "Docker repository for Simple Ticket & Alert System"
  format        = "DOCKER"

  depends_on = [google_project_service.apis]
}

resource "google_pubsub_topic" "ticket_events" {
  project = var.project_id
  name    = var.pubsub_topic_name

  depends_on = [google_project_service.apis]
}

resource "google_pubsub_subscription" "ticket_events_test_sub" {
  project                    = var.project_id
  name                       = "${var.pubsub_topic_name}-test-sub"
  topic                      = google_pubsub_topic.ticket_events.id
  ack_deadline_seconds       = 20
  message_retention_duration = "604800s"
}

resource "google_storage_bucket" "ticket_images" {
  project                     = var.project_id
  name                        = var.bucket_name
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = true

  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type = "Delete"
    }
  }

  depends_on = [google_project_service.apis]
}
