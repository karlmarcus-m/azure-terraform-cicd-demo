# Azure Terraform CI/CD Demo

[![CI/CD - Flask to Azure Container Apps](https://github.com/karlmarcus-m/azure-terraform-cicd-demo/actions/workflows/test.yml/badge.svg)](https://github.com/karlmarcus-m/azure-terraform-cicd-demo/actions/workflows/test.yml)

A small Cloud/DevOps portfolio project built with Python, Flask, Docker, Terraform, Microsoft Azure and GitHub Actions.

The goal of this project was to learn how a simple application can be containerized, managed with Infrastructure as Code and deployed automatically to Azure.

## What the project does

The project contains a small Flask API that runs inside a Docker container.

Terraform is used to manage both local Docker infrastructure and the Azure resources used by the application.

GitHub Actions runs tests and checks automatically. When changes are pushed to the `main` branch, a new Docker image is built, pushed to Azure Container Registry and deployed to Azure Container Apps.

## Technologies

- Python
- Flask
- pytest
- Docker
- Terraform
- Microsoft Azure
- Azure Container Registry
- Azure Container Apps
- Managed Identity
- GitHub Actions

## Application

The Flask application has two endpoints:

```text
/
```

Returns basic information about the application.

```text
/health
```

Used as a simple health check.

The deployed application is available at:

```text
https://ca-azure-terraform-demo.ashysea-0f9b4a98.swedencentral.azurecontainerapps.io
```

Health endpoint:

```text
https://ca-azure-terraform-demo.ashysea-0f9b4a98.swedencentral.azurecontainerapps.io/health
```

## Project structure

```text
.github/workflows/   GitHub Actions CI/CD workflow
app/                 Flask application
docs/                Project documentation
terraform/           Azure infrastructure
terraform-local/     Local Docker infrastructure
tests/               Python tests
.dockerignore
.gitignore
Dockerfile
README.md
requirements-dev.txt
```

## Run locally

Build the Docker image:

```bash
docker build -t azure-terraform-demo .
```

Run the container:

```bash
docker run --rm -p 8000:8000 azure-terraform-demo
```

The application is then available at:

```text
http://localhost:8000
http://localhost:8000/health
```

## Run tests

Install the development dependencies:

```bash
python -m pip install -r requirements-dev.txt
```

Run the tests:

```bash
python -m pytest
```

## Local Terraform

The `terraform-local` directory contains a simple Terraform configuration that manages the Docker container locally.

Initialize Terraform:

```bash
terraform -chdir=terraform-local init
```

Check the changes:

```bash
terraform -chdir=terraform-local plan
```

Create the container:

```bash
terraform -chdir=terraform-local apply
```

Remove it:

```bash
terraform -chdir=terraform-local destroy
```

## Azure infrastructure

The Azure infrastructure is managed with Terraform.

The project currently uses:

- Azure Resource Group
- Azure Container Registry
- Azure Container Apps
- User Assigned Managed Identity
- Azure role assignments

The Container App uses a managed identity to pull the Docker image from Azure Container Registry.

Most of the Azure resources are deployed in Sweden Central because of the region restrictions of the Azure for Students subscription used for the project.

## CI/CD

GitHub Actions handles testing and deployment.

For every push or pull request to `main`, the workflow:

1. installs the Python dependencies
2. runs the pytest tests
3. builds the Docker image
4. starts the container and checks the `/health` endpoint
5. validates the Terraform configurations

When a change is pushed directly to `main`, the deployment job also:

1. authenticates to Azure using OpenID Connect (OIDC)
2. builds a new Docker image
3. pushes the image to Azure Container Registry
4. updates the Azure Container App
5. checks the deployed `/health` endpoint

Docker images are tagged with the Git commit SHA instead of only using the `latest` tag.

## Architecture

```mermaid
flowchart LR
    A[GitHub Repository] --> B[GitHub Actions]
    B --> C[Tests]
    B --> D[Docker Build]
    D --> E[Azure Container Registry]
    E --> F[Azure Container Apps]
    F --> G[Flask API]

    H[Terraform] --> I[Azure Infrastructure]
```

## Authentication

GitHub Actions connects to Azure using OIDC and a dedicated Azure managed identity.

This means the workflow does not need a permanent Azure password or client secret stored in the repository.

The Container App also uses its own managed identity to access Azure Container Registry.

## Terraform

The Azure Terraform configuration is located in:

```text
terraform/
```

Useful commands:

```bash
terraform -chdir=terraform init
terraform -chdir=terraform fmt
terraform -chdir=terraform validate
terraform -chdir=terraform plan
```

Terraform is used for the Azure infrastructure, while GitHub Actions handles deployment of new application versions.

## What I learned

This project helped me practice:

- Docker basics
- writing and testing a small Python API
- Infrastructure as Code with Terraform
- working with Azure resources
- Azure Container Registry and Container Apps
- managed identities and Azure permissions
- CI/CD with GitHub Actions
- deploying a containerized application automatically

This is a learning and portfolio project, so the application itself is intentionally simple. The main focus is the Cloud/DevOps workflow around it.