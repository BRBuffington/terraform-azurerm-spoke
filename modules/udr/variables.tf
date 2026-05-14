variable "name" {
  description = "Name of the route table."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group hosting the route table."
  type        = string
}

variable "routes" {
  description = <<-EOT
    Map of routes. Key is the route name. Each value supports
    azurerm_route arguments. Set next_hop_in_ip_address only when
    next_hop_type = "VirtualAppliance".
  EOT
  type = map(object({
    address_prefix         = string
    next_hop_type          = string
    next_hop_in_ip_address = optional(string)
  }))
  default = {}
}

variable "disable_bgp_route_propagation" {
  description = "Disable BGP propagation on the route table."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to the route table."
  type        = map(string)
  default     = {}
}
