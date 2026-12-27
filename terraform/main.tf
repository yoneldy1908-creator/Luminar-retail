variable "project_id" { type = string }

provider "google" {
  project = var.project_id
  region  = "us-central1"
}

resource "google_compute_network" "red" {
  name                    = "rs-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subred" {
  name                     = "rs-subred"
  network                  = google_compute_network.red.id
  region                   = "us-central1"
  ip_cidr_range            = "10.10.0.0/24"
  private_ip_google_access = true
}
