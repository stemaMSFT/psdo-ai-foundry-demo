output "hub_discovery_url" {
  description = "The discovery URL of the AI Foundry hub."
  value       = azapi_resource.hub.output.properties.discoveryUrl
}

output "hub_workspace_id" {
  description = "The workspace ID of the AI Foundry hub."
  value       = azapi_resource.hub.output.properties.workspaceId
}

output "project_id" {
  description = "The resource ID of the AI Foundry project."
  value       = azapi_resource.project.id
}

output "project_principal_id" {
  description = "The principal ID of the AI Foundry project's managed identity."
  value       = azapi_resource.project.identity[0].principal_id
}