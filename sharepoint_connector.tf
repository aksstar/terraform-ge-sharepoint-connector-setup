# ==============================================================================
# GEMINI ENTERPRISE: SANITIZED SHAREPOINT CONNECTOR TEMPLATE
# ==============================================================================

# --- Required Terraform Variables ---

variable "project_id" {
  description = "The Google Cloud Project ID"
  type        = string
}

variable "location" {
  description = "The location for Discovery Engine resources (e.g., 'us' or 'global')"
  type        = string
  default     = "us"
}

variable "tenant_id" {
  description = "The Microsoft Entra ID (Azure AD) Tenant ID"
  type        = string
}

variable "sharepoint_client_id" {
  description = "The Application (client) ID registered in Microsoft Entra ID"
  type        = string
}

variable "sharepoint_client_secret" {
  description = "The Client Secret registered in Microsoft Entra ID"
  type        = string
  sensitive   = true
}

variable "sharepoint_instance_uri" {
  description = "The root SharePoint site/instance URI (e.g., 'https://<your-tenant>.sharepoint.com')"
  type        = string
}

variable "sharepoint_allowed_sites" {
  description = "List of SharePoint sites allowed to be crawled by the connector"
  type        = list(string)
  default     = []
}

# --- Local Configurations & Helpers ---

locals {
  # Standardize URI schema by ensuring it starts with https://
  sharepoint_uri = startswith(var.sharepoint_instance_uri, "https://") ? var.sharepoint_instance_uri : "https://${var.sharepoint_instance_uri}"
}

# Generate a suffix to allow easy recreation of engines/connectors if destroyed/recreated
resource "random_id" "suffix" {
  byte_length = 4
}

# Get access token for API patching
data "google_client_config" "default" {}

# --- SharePoint Federated & Actions Connector Resource ---

resource "google_discovery_engine_data_connector" "sharepoint_connector" {
  provider = google-beta

  location                = var.location
  project                 = var.project_id
  collection_id           = "sharepoint-connector-${random_id.suffix.hex}"
  collection_display_name = "SharePoint Connector"

  data_source = "sharepoint_federated_search"

  # Sync schedule (e.g., daily sync)
  refresh_interval = "86400s"

  json_params = jsonencode({
    "client_id"     = var.sharepoint_client_id
    "client_secret" = var.sharepoint_client_secret
    "refresh_token" = "dummy_refresh_token" # Initially dummy; replaced on first OAuth authentication flow
    "tenant_id"     = var.tenant_id
    "instance_uri"  = local.sharepoint_uri
    "structured_search_filter" = {
      "Site" = var.sharepoint_allowed_sites
    }
  })

  # Destination config for federated access/crawling
  destination_configs {
    key = "url"
    destinations {
      host = local.sharepoint_uri
    }
  }

  # Crawl targets (Entity Types)
  entities { entity_name = "file" }
  entities { entity_name = "page" }
  entities { entity_name = "comment" }
  entities { entity_name = "event" }
  entities { entity_name = "site" }

  connector_modes = ["FEDERATED"]

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      action_config,
      connector_modes,
      destination_configs,
      json_params # Ignore json_params so OAuth token refresh flows don't trigger perpetual diffs
    ]
  }
}
