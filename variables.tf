variable "resource_group_name" {
  description = "The name of the resource group."
  type        = string
}

variable "location" {
  description = "The Azure region where resources will be created."
  type        = string
}

variable "prefix" {
  description = "A prefix used to generate unique resource names."
  type        = string
  default     = "demo"
}

variable "key_vault_id" {
  description = "The Key Vault ID that should be used by the AI Foundry Hub."
  type        = string
}

variable "storage_account_id" {
  description = "The Storage Account ID that should be used by the AI Foundry Hub."
  type        = string
}