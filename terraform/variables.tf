variable "project_id" {
  description = "GCP Project ID"
  type        = string
  default     = "project-cc2117db-f53e-4a19-a44"
}

variable "region" {
  description = "Default GCP Region"
  type        = string
  default     = "asia-southeast1"
}

variable "artifact_repo_name" {
  description = "Artifact Registry repository name for Docker images"
  type        = string
  default     = "ticket-repo"
}

variable "pubsub_topic_name" {
  description = "Pub/Sub topic name for ticket and IoT events"
  type        = string
  default     = "ticket-events"
}

variable "bucket_name" {
  description = "Cloud Storage bucket name for ticket attachments (must be globally unique)"
  type        = string
  default     = "ticket-images-project-cc2117db-f53e-4a19-a44"
}
