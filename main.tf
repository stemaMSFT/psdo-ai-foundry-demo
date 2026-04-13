resource "azurerm_ai_foundry" "example" {
  name                = "example-ai-foundry"
  location            = var.location
  resource_group_name = var.resource_group_name
  key_vault_id        = var.key_vault_id
  storage_account_id  = var.storage_account_id

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = "Development"
  }
}

resource "azurerm_ai_foundry_project" "example" {
  name                  = "example-ai-foundry-project"
  location              = var.location
  ai_services_hub_id    = azurerm_ai_foundry.example.id

  description           = "Project for deploying Anthropic Claude Sonnet agent"
  friendly_name         = "Claude Sonnet Project"
  high_business_impact_enabled = false

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = "Development"
  }
}