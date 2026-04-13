# Code Review: psdo-ai-foundry-demo

Reviewed against the `hashicorp/terraform-provider-azurerm` documentation for `azurerm_ai_foundry` and `azurerm_ai_foundry_project`.

---

## HIGH Severity

### 1. Legacy (Hub-classic) resources in use

Both `azurerm_ai_foundry` and `azurerm_ai_foundry_project` are explicitly documented as **"Microsoft Foundry Hub (classic)"** — a legacy pattern.

> *"Hub‑based projects are considered legacy and are not compatible with the new Foundry experience. Microsoft recommends using the new Microsoft Foundry resource / project resource."*
> — azurerm provider docs for both resource types

For new workloads, the recommended resources are `azurerm_ai_foundry` (new-style) and corresponding new project resources. Verify the intended resource types match the current GA offerings before deploying or presenting as a demo.

### 2. No Key Vault access policy for the hub's managed identity

`azurerm_ai_foundry` is given a `key_vault_id` and uses a `SystemAssigned` managed identity, but no `azurerm_key_vault_access_policy` (or RBAC role assignment) is created to grant that identity access to the Key Vault. The official provider example includes:

```hcl
resource "azurerm_key_vault_access_policy" "example" {
  key_vault_id = azurerm_key_vault.example.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  key_permissions = ["Create", "Get", "Delete", "Purge", "GetRotationPolicy"]
}
```

Without this, the hub will be unable to use the Key Vault at runtime.

### 3. Project location is decoupled from the hub's location

`azurerm_ai_foundry_project` uses `var.location` rather than `azurerm_ai_foundry.example.location`. If the variable value differs from the hub's actual location, a `location` mismatch will force resource recreation (both arguments are `ForceNew`). The official example pins the project to the hub:

```hcl
location = azurerm_ai_foundry.example.location
```

---

## MEDIUM Severity

### 4. No `required_providers` block or provider version constraint

`provider.tf` contains only:

```hcl
provider "azurerm" {
  features {}
}
```

There is no `terraform` block with `required_version` or `required_providers`. Without version pinning, `terraform init` will resolve the latest provider, which may introduce breaking changes between runs.

Recommended addition:

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
```

### 5. Hardcoded resource names

`"example-ai-foundry"` and `"example-ai-foundry-project"` are hardcoded literals. In any environment where multiple instances may be deployed (or the demo is run more than once in the same subscription/region), these names will conflict. Names should be variables with sensible defaults, or generated with a suffix (e.g. `random_id` or a `var.prefix`).

---

## LOW Severity

### 6. No outputs defined

`outputs.tf` contains only a comment. The `azurerm_ai_foundry` resource exposes `discovery_url` and `workspace_id`; `azurerm_ai_foundry_project` exposes `project_id` and `principal_id`. None of these are surfaced. For a demo, meaningful outputs aid verification and downstream consumption.

### 7. Redundant `high_business_impact_enabled = false`

This is the documented default for `azurerm_ai_foundry_project`. Explicitly setting it to `false` is noise; it can be removed unless the intent is to document that HBI was considered and deliberately disabled.

### 8. No Application Insights configured

`azurerm_ai_foundry` supports an optional `application_insights_id`. Without it, there is no telemetry or monitoring for the hub. For a demo this reduces observability and makes it harder to demonstrate the platform's capabilities.

---

## Informational

### 9. `public_network_access` defaults to `Enabled`

`azurerm_ai_foundry` has `public_network_access` defaulting to `"Enabled"` when not set. For a demo this is likely intentional, but it should be called out if the demo is ever used as a template for a production deployment.

### 10. No `managed_network` / network isolation configured

The `managed_network` block is omitted, so `isolation_mode` defaults to `Disabled`. This is acceptable for a demo but inconsistent with enterprise production guidance.

---

## Summary

| # | Severity | Issue |
|---|----------|-------|
| 1 | HIGH | Both resources use the legacy Hub-classic pattern |
| 2 | HIGH | Missing Key Vault access policy for hub managed identity |
| 3 | HIGH | Project location should reference hub location, not `var.location` |
| 4 | MEDIUM | No provider/Terraform version pinning |
| 5 | MEDIUM | Hardcoded resource names risk deployment conflicts |
| 6 | LOW | No outputs exported |
| 7 | LOW | Redundant explicit default (`high_business_impact_enabled = false`) |
| 8 | LOW | No Application Insights linked |
| 9 | INFO | `public_network_access` is `Enabled` by default |
| 10 | INFO | No managed network isolation configured |
