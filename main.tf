data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "example" {
  name = var.resource_group_name
}

resource "azurerm_key_vault_access_policy" "deployer" {
  key_vault_id = var.key_vault_id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  key_permissions = ["Create", "Get", "Delete", "Purge", "GetRotationPolicy"]
}

resource "azapi_resource" "hub" {
  type      = "Microsoft.MachineLearningServices/workspaces@2024-10-01"
  name      = "${var.prefix}-ai-foundry"
  location  = var.location
  parent_id = data.azurerm_resource_group.example.id

  identity {
    type = "SystemAssigned"
  }

  body = {
    kind = "Hub"
    sku = {
      name = "Basic"
      tier = "Basic"
    }
    properties = {
      keyVault       = var.key_vault_id
      storageAccount = var.storage_account_id
    }
  }

  tags = {
    Environment = "Development"
  }

  response_export_values = ["properties.discoveryUrl", "properties.workspaceId"]
}

resource "azurerm_key_vault_access_policy" "hub" {
  key_vault_id = var.key_vault_id
  tenant_id    = azapi_resource.hub.identity[0].tenant_id
  object_id    = azapi_resource.hub.identity[0].principal_id

  key_permissions = ["Create", "Get", "Delete", "Purge", "GetRotationPolicy"]
}

resource "azapi_resource" "project" {
  type      = "Microsoft.MachineLearningServices/workspaces@2024-10-01"
  name      = "${var.prefix}-ai-foundry-project"
  location  = azapi_resource.hub.location
  parent_id = data.azurerm_resource_group.example.id

  identity {
    type = "SystemAssigned"
  }

  body = {
    kind = "Project"
    sku = {
      name = "Basic"
      tier = "Basic"
    }
    properties = {
      hubResourceId = azapi_resource.hub.id
      description   = "Project for deploying Anthropic Claude Sonnet agent"
      friendlyName  = "Claude Sonnet Project"
    }
  }

  tags = {
    Environment = "Development"
  }

  response_export_values = ["properties.projectId"]
}
