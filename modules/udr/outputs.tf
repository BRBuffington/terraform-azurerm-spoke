output "id" {
  description = "Resource ID of the route table."
  value       = azurerm_route_table.this.id
}

output "name" {
  description = "Name of the route table."
  value       = azurerm_route_table.this.name
}

output "resource_group_name" {
  description = "Resource group hosting the route table."
  value       = azurerm_route_table.this.resource_group_name
}
