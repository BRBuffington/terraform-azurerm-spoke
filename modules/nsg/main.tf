resource "azurerm_network_security_group" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "this" {
  for_each = var.rules == null ? {} : var.rules

  name                                       = each.key
  network_security_group_name                = azurerm_network_security_group.this.name
  resource_group_name                        = var.resource_group_name
  priority                                   = each.value.priority
  direction                                  = each.value.direction
  access                                     = each.value.access
  protocol                                   = each.value.protocol
  description                                = try(each.value.description, null)
  source_port_range                          = try(each.value.source_port_range, null)
  source_port_ranges                         = try(each.value.source_port_ranges, null)
  destination_port_range                     = try(each.value.destination_port_range, null)
  destination_port_ranges                    = try(each.value.destination_port_ranges, null)
  source_address_prefix                      = try(each.value.source_address_prefix, null)
  source_address_prefixes                    = try(each.value.source_address_prefixes, null)
  destination_address_prefix                 = try(each.value.destination_address_prefix, null)
  destination_address_prefixes               = try(each.value.destination_address_prefixes, null)
  source_application_security_group_ids      = try(each.value.source_application_security_group_ids, null)
  destination_application_security_group_ids = try(each.value.destination_application_security_group_ids, null)
}

resource "azurerm_network_watcher_flow_log" "this" {
  count = var.nsg_flow_logs_settings == null ? 0 : 1

  name                      = "fl-${var.name}"
  network_watcher_name      = var.nsg_flow_logs_settings.network_watcher_name
  resource_group_name       = var.nsg_flow_logs_settings.network_watcher_resource_group_name
  network_security_group_id = azurerm_network_security_group.this.id
  storage_account_id        = var.nsg_flow_logs_settings.storage_account_id
  enabled                   = try(var.nsg_flow_logs_settings.enabled, true)
  version                   = try(var.nsg_flow_logs_settings.version, 2)

  retention_policy {
    enabled = true
    days    = try(var.nsg_flow_logs_settings.retention_days, 30)
  }

  dynamic "traffic_analytics" {
    for_each = try(var.nsg_flow_logs_settings.traffic_analytics, null) == null ? [] : [var.nsg_flow_logs_settings.traffic_analytics]
    content {
      enabled               = traffic_analytics.value.enabled
      workspace_id          = traffic_analytics.value.workspace_id
      workspace_region      = traffic_analytics.value.workspace_region
      workspace_resource_id = traffic_analytics.value.workspace_resource_id
      interval_in_minutes   = try(traffic_analytics.value.interval_in_minutes, 10)
    }
  }

  tags = var.tags
}
