output "id" {
  description = "Resource ID of the NSG."
  value       = azurerm_network_security_group.this.id
}

output "name" {
  description = "Name of the NSG."
  value       = azurerm_network_security_group.this.name
}

output "resource_group_name" {
  description = "Resource group hosting the NSG."
  value       = azurerm_network_security_group.this.resource_group_name
}
