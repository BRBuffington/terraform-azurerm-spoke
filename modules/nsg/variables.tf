variable "name" {
  description = "Name of the NSG."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group hosting the NSG."
  type        = string
}

variable "rules" {
  description = <<-EOT
    Map of NSG security rules. Key is rule name. Each value supports the
    standard azurerm_network_security_rule arguments. Use `null` to skip rule
    creation (module emits no rules).
  EOT
  type = map(object({
    priority                                   = number
    direction                                  = string
    access                                     = string
    protocol                                   = string
    source_port_range                          = optional(string)
    source_port_ranges                         = optional(list(string))
    destination_port_range                     = optional(string)
    destination_port_ranges                    = optional(list(string))
    source_address_prefix                      = optional(string)
    source_address_prefixes                    = optional(list(string))
    destination_address_prefix                 = optional(string)
    destination_address_prefixes               = optional(list(string))
    description                                = optional(string)
    source_application_security_group_ids      = optional(list(string))
    destination_application_security_group_ids = optional(list(string))
  }))
  default = null
}

variable "nsg_flow_logs_settings" {
  description = <<-EOT
    Optional NSG flow logs configuration. Set to `null` to skip flow log
    creation. Note: requires a pre-existing Network Watcher and a storage
    account in the same region as the NSG.
  EOT
  type = object({
    network_watcher_name                = string
    network_watcher_resource_group_name = string
    storage_account_id                  = string
    retention_days                      = optional(number, 30)
    enabled                             = optional(bool, true)
    version                             = optional(number, 2)
    traffic_analytics = optional(object({
      enabled               = bool
      workspace_id          = string
      workspace_region      = string
      workspace_resource_id = string
      interval_in_minutes   = optional(number, 10)
    }))
  })
  default = null
}

variable "tags" {
  description = "Tags applied to the NSG."
  type        = map(string)
  default     = {}
}
