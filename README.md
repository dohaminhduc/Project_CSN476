# Fullstack Azure Project (React & ASP.NET Core)

This repository contains the architecture, Infrastructure as Code (IaC), and CI/CD pipelines to run a Fullstack project on Microsoft Azure using the **Azure for Students** subscription.

## Architecture

*   **Frontend:** React.js deployed to Azure Static Web Apps (Free Tier).
*   **Backend:** ASP.NET Core Web API running in a Docker Container on Azure App Service (Linux, B1 Tier).
*   **Database:** Azure SQL Database (Basic Tier - 5 DTU).
*   **CI/CD:** GitHub Actions.
*   **Registry:** GitHub Container Registry (ghcr.io) for storing backend Docker images securely and for free.

## Project Structure

```
.
├── .github/
│   └── workflows/
│       ├── backend-ci-cd.yml      # CI/CD pipeline for the backend
│       └── frontend-ci-cd.yml     # CI/CD pipeline for the frontend
├── backend/                       # Place your ASP.NET Core code here
│   └── Dockerfile                 # Required to build the container
├── frontend/                      # Place your React code here (e.g. from Vite or CRA)
└── terraform/
    ├── main.tf                    # Azure resources configuration
    ├── variables.tf               # Terraform variables
    └── outputs.tf                 # Useful outputs like connection strings
```

## Step 1: Infrastructure Provisioning (Terraform)

You need to provision the Azure resources first before the pipelines can deploy anything.

### Prerequisites
1.  Install [Terraform](https://developer.hashicorp.com/terraform/downloads).
2.  Install [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli).
3.  Login to your Azure account:
    ```bash
    az login
    ```
    *Ensure you are using the Azure for Students subscription.*

### Execution
1. Navigate to the Terraform directory:
   ```bash
   cd terraform
   ```
2. Initialize Terraform:
   ```bash
   terraform init
   ```
3. Plan the deployment. You will be prompted to enter a strong password for `sql_admin_password` and your GitHub PAT for `docker_registry_server_password` (this is needed so App Service can pull the image from GHCR).
   ```bash
   terraform plan
   ```
4. Apply the configuration:
   ```bash
   terraform apply
   ```
5. Note the outputs. You will need them for the next steps!

## Step 2: GitHub Secrets Configuration

To securely deploy using GitHub Actions, you must store credentials as Repository Secrets.

Go to your GitHub Repository -> **Settings** -> **Secrets and variables** -> **Actions** -> **New repository secret**.

Add the following secrets:

1.  **`AZURE_STATIC_WEB_APPS_API_TOKEN`**:
    *   **Value:** Get this from the Terraform output `frontend_deployment_token`, or go to the Azure Portal -> Static Web Apps -> Manage Deployment Token.
2.  **`AZURE_WEBAPP_PUBLISH_PROFILE`**:
    *   **Value:** Go to the Azure Portal -> App Services -> Your backend app -> Get Publish Profile. Open the downloaded file and copy the entire XML content.

*(Note: `GITHUB_TOKEN` is automatically provided by GitHub Actions to push images to `ghcr.io`, so you don't need to manually create it).*

## Step 3: CI/CD Pipelines

The CI/CD pipelines are fully automated and trigger on pushes to the `main` branch.

### Backend Pipeline (`backend-ci-cd.yml`)
1. Place your ASP.NET Core code in the `backend/` folder.
2. Ensure you have a valid `Dockerfile` in the `backend/` directory.
3. Push changes to the `main` branch.
4. The pipeline will build, test, package into a Docker container, push to `ghcr.io`, and deploy to Azure App Service.

### Frontend Pipeline (`frontend-ci-cd.yml`)
1. Place your React application code in the `frontend/` folder.
2. Ensure `package.json` has standard `build` scripts (outputs to `dist` or `build`). Modify `output_location` in `frontend-ci-cd.yml` if necessary.
3. Push changes to the `main` branch.
4. The pipeline will automatically build and deploy the React app to Azure Static Web Apps.

## Environment Variables & Database Connection

*   **Database Credentials:** The backend App Service automatically receives the database connection string as an environment variable named `ConnectionStrings__DefaultConnection` via Terraform. You do not need to hardcode it!
*   **Firewall:** The Terraform script automatically configures the Azure SQL Database to allow access from Azure Services, so your App Service can connect seamlessly.
