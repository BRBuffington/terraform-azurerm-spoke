output "id" {
  description = "Resource ID of the spoke VNet."
  value       = local.vnet_id
}

output "name" {
  description = "Name of the spoke VNet."
  value       = local.vnet_name
}

output "address_space" {
  description = "Address space of the spoke VNet."
  value       = var.create_virtual_network ? azurerm_virtual_network.this[0].address_space : data.azurerm_virtual_network.existing[0].address_space
}

output "subnet_ids" {
  description = "Map of subnet name to resource ID."
  value       = { for k, v in azurerm_subnet.this : k => v.id }
}

output "subnet_address_prefixes" {
  description = "Map of subnet name to address prefixes."
  value       = { for k, v in azurerm_subnet.this : k => v.address_prefixes }
}

output "hubgw_route_table_id" {
  description = "Resource ID of the hubgw route table, or null when not created."
  value       = var.add_route_to_hubgw ? azurerm_route_table.hubgw[0].id : null
}

output "hubtrust_route_table_id" {
  description = "Resource ID of the hubtrust route table, or null when not created."
  value       = var.add_route_to_hubtrust ? azurerm_route_table.hubtrust[0].id : null
}

output "peering_ids" {
  description = "List of peering resource IDs (empty when peer_to_hub is false or hub_vnet_id is null)."
  value = local.peering_enabled ? [
    azurerm_virtual_network_peering.spoke_to_hub[0].id,
    azurerm_virtual_network_peering.hub_to_spoke[0].id,
  ] : []
}
