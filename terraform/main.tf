terraform {
  required_version = ">= 1.10.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    project     = "azure-terraform-cicd-demo"
    environment = "demo"
    owner       = "Marcus Morel"
  }
}

resource "azurerm_container_registry" "main" {
  name                = "marcusaztfdemob0b1"
  resource_group_name = azurerm_resource_group.main.name
  location            = "swedencentral"
  sku                 = "Basic"
  admin_enabled       = false

  tags = {
    project     = "azure-terraform-cicd-demo"
    environment = "demo"
    owner       = "Marcus Morel"
  }
}

resource "azurerm_user_assigned_identity" "container_app" {
  name                = "id-azure-terraform-demo"
  resource_group_name = azurerm_resource_group.main.name
  location            = "swedencentral"

  tags = {
    project     = "azure-terraform-cicd-demo"
    environment = "demo"
    owner       = "Marcus Morel"
  }
}

resource "azurerm_role_assignment" "acr_pull" {
  scope                            = azurerm_container_registry.main.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_user_assigned_identity.container_app.principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}

resource "azurerm_container_app_environment" "main" {
  name                = "cae-azure-terraform-demo"
  location            = "swedencentral"
  resource_group_name = azurerm_resource_group.main.name

  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }

  tags = {
    project     = "azure-terraform-cicd-demo"
    environment = "demo"
    owner       = "Marcus Morel"
  }
}

resource "azurerm_container_app" "main" {
  name                         = "ca-azure-terraform-demo"
  container_app_environment_id = azurerm_container_app_environment.main.id
  resource_group_name          = azurerm_resource_group.main.name
  revision_mode                = "Single"
  workload_profile_name        = "Consumption"

  identity {
    type = "UserAssigned"

    identity_ids = [
      azurerm_user_assigned_identity.container_app.id
    ]
  }

  registry {
    server   = azurerm_container_registry.main.login_server
    identity = azurerm_user_assigned_identity.container_app.id
  }

  template {
    min_replicas                = 0
    max_replicas                = 1
    cooldown_period_in_seconds  = 300
    polling_interval_in_seconds = 30

    http_scale_rule {
      name                = "http-scaler"
      concurrent_requests = "10"
    }

    container {
      name   = "flask-app"
      image  = "${azurerm_container_registry.main.login_server}/azure-terraform-demo:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled = true
    target_port      = 8000
    transport        = "http"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  depends_on = [
    azurerm_role_assignment.acr_pull
  ]

  tags = {
    project     = "azure-terraform-cicd-demo"
    environment = "demo"
    owner       = "Marcus Morel"
  }

  lifecycle {
    ignore_changes = [
      template[0].cooldown_period_in_seconds,
      template[0].polling_interval_in_seconds,
      ingress[0].traffic_weight,
      template[0].container[0].image
    ]
  }



}
