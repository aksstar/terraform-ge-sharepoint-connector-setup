terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.7"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 7.7"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.location
}

provider "google-beta" {
  project = var.project_id
  region  = var.location
}
