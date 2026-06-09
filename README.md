# SharePoint Vertex AI Connector - Implementation Notes

This project provides a Terraform configuration to deploy a SharePoint Federated Search connector in Vertex AI Search (Discovery Engine). It securely connects your Microsoft SharePoint instance to Google Cloud, enabling semantic search and indexing of your SharePoint content (files, pages, comments, events, and sites).

**Official Documentation:** [Connect SharePoint using Terraform](https://docs.cloud.google.com/gemini/enterprise/docs/connectors/connect-terraform)

## Architecture & Configuration

This configuration utilizes the `google-beta` provider to define a `google_discovery_engine_data_connector`. 

### Key Files
- `providers.tf`: Configures the required Terraform providers (Google and Google Beta version `~> 7.7`).
- `sharepoint_connector.tf`: Defines the main connector resource, mapping SharePoint entities to Discovery Engine.
- `terraform.tfvars`: Configuration file to define your specific Entra ID and SharePoint details (this should not be committed to version control).

### Security & Authentication
The connector authenticates using OAuth with Microsoft Entra ID. You will need a registered App Registration with the necessary Microsoft Graph API permissions to read SharePoint content.

## Deployment Instructions

### 1. Prerequisites
Ensure you have the following credentials ready:
- Google Cloud Project ID
- Microsoft Entra ID (Azure AD) Tenant ID
- Entra ID Application (Client) ID and Secret
- SharePoint Instance URI (e.g., `https://<your-tenant>.sharepoint.com`)

### 2. Setup
Clone this repository and initialize Terraform:
```bash
terraform init -upgrade
```

### 3. Configure Variables
Create a `terraform.tfvars` file (ensure this is ignored in your version control to protect secrets). Use the following template:

```hcl
project_id               = "YOUR_PROJECT_ID"
location                 = "us"
tenant_id                = "YOUR_TENANT_ID"
sharepoint_client_id     = "YOUR_CLIENT_ID"
sharepoint_client_secret = "YOUR_CLIENT_SECRET"
sharepoint_instance_uri  = "https://<your-tenant>.sharepoint.com"

# Optional: Restrict crawling to specific sites
sharepoint_allowed_sites = [
  "https://<your-tenant>.sharepoint.com/sites/<your-site>"
]
```

### 4. Deploy
Plan and apply the configuration:
```bash
terraform plan
terraform apply
```

### 5. Finalize OAuth (First-time setup)
After a successful deployment, navigate to the Google Cloud Console > Vertex AI Search and Conversation > Data Stores. Locate the newly created SharePoint data store and follow the prompt to complete the initial OAuth consent flow. This step exchanges the temporary configuration for a persistent refresh token.

## Changes Implemented for Successful Deployment

The following modifications were incorporated to ensure compatibility with the current Discovery Engine API and Terraform Provider:

- **Provider Version**: Requires `google` and `google-beta` providers `~> 7.7`.
- **Data Source**: Uses `sharepoint_federated_search`, specifically designed for Federated Search modes in the current API version.
- **Parameter Refactoring**: Uses a JSON-encoded `json_params` block for all configuration parameters, including the mandatory `o365_environment_type = "ONLINE"`.
- **Mode Selection**: Exclusively uses `["FEDERATED"]` for the `connector_modes`. Actions are omitted, focusing purely on content indexing.
- **Site Filtering Optimization**: Integrates the SharePoint site allowed list natively into `json_params` via `structured_search_filter`.
- **Deployment Stability**: Enforces `ignore_changes` on dynamic fields like OAuth tokens (`json_params`) to prevent perpetual state differences during subsequent `terraform plan` runs.
