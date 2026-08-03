# Azure Terraform CI/CD Demo

[![Test Flask application](https://github.com/karlmarcusmorel-cpu/azure-terraform-cicd-demo/actions/workflows/test.yml/badge.svg)](https://github.com/karlmarcusmorel-cpu/azure-terraform-cicd-demo/actions/workflows/test.yml)

A Cloud and DevOps portfolio project built with Python, Flask, Docker, Terraform and GitHub Actions.

## Features

- Flask REST API
- Docker container
- Local Docker infrastructure managed with Terraform
- Automated tests with pytest
- GitHub Actions workflow
- Azure Terraform configuration for future deployment

## API endpoints

- `/` returns the application status
- `/health` returns the health status

## Run with Docker

Build the image:

```powershell
docker build -t azure-terraform-demo .
```

Run the container:

```powershell
docker run --rm -p 8000:8000 azure-terraform-demo
```

Open:

```text
http://localhost:8000
http://localhost:8000/health
```

## Run tests

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
.\.venv\Scripts\python.exe -m pytest
```

## Manage the container with Terraform

```powershell
terraform -chdir=terraform-local init
terraform -chdir=terraform-local plan
terraform -chdir=terraform-local apply
```

Remove the local container:

```powershell
terraform -chdir=terraform-local destroy
```

## Project structure

```text
.github/workflows/   GitHub Actions workflows
app/                 Flask application
terraform/           Azure Terraform configuration
terraform-local/     Local Docker Terraform configuration
tests/               Python tests
Dockerfile           Docker image configuration
```

## Future development

The Azure configuration will later be used to deploy the application to Microsoft Azure.