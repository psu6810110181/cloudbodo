variable "enable_lb" {
  description = "Toggle External Application Load Balancer (set true only during demo to save credits)"
  type        = bool
  default     = false
}

variable "cloud_run_service_name" {
  description = "Cloud Run service name"
  type        = string
  default     = "ticket-app"
}

resource "google_compute_region_network_endpoint_group" "cloudrun_neg" {
  count                 = var.enable_lb ? 1 : 0
  name                  = "${var.cloud_run_service_name}-neg"
  network_endpoint_type = "SERVERLESS"
  region                = var.region

  cloud_run {
    service = var.cloud_run_service_name
  }
}

resource "google_compute_backend_service" "ticket_backend" {
  count                 = var.enable_lb ? 1 : 0
  name                  = "${var.cloud_run_service_name}-backend"
  protocol              = "HTTP"
  load_balancing_scheme = "EXTERNAL_MANAGED"

  backend {
    group = google_compute_region_network_endpoint_group.cloudrun_neg[0].id
  }
}

resource "google_compute_url_map" "ticket_url_map" {
  count           = var.enable_lb ? 1 : 0
  name            = "${var.cloud_run_service_name}-url-map"
  default_service = google_compute_backend_service.ticket_backend[0].id
}

resource "google_compute_target_http_proxy" "ticket_http_proxy" {
  count   = var.enable_lb ? 1 : 0
  name    = "${var.cloud_run_service_name}-http-proxy"
  url_map = google_compute_url_map.ticket_url_map[0].id
}

resource "google_compute_global_forwarding_rule" "ticket_forwarding_rule" {
  count                 = var.enable_lb ? 1 : 0
  name                  = "${var.cloud_run_service_name}-forwarding-rule"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "80"
  target                = google_compute_target_http_proxy.ticket_http_proxy[0].id
}

output "lb_ip_address" {
  description = "External Load Balancer IP (active only when enable_lb = true)"
  value       = var.enable_lb ? google_compute_global_forwarding_rule.ticket_forwarding_rule[0].ip_address : "LB disabled (enable_lb = false)"
}
