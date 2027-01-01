terraform {
  backend "gcs" {
    bucket = "tfstate-project-cc2117db-f53e-4a19-a44"
    prefix = "terraform/state"
  }
}
