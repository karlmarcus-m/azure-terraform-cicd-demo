terraform {
  required_version = ">= 1.10.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_container" "flask_app" {
  name  = "azure-terraform-demo-tf"
  image = "azure-terraform-demo:latest"

  ports {
    internal = 8000
    external = 8000
  }
}

output "application_url" {
  value = "http://localhost:8000"
}