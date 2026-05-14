variable "virtual_network_name" {
  description = "Name of the spoke virtual network."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group hosting the VNet and its subnets."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "address_space" {
  description = "CIDR list for the spoke VNet."
  type        = list(string)
}

variable "dns_servers" {
  description = "DNS servers configured on the VNet. Empty list = Azure-provided DNS."
  type        = list(string)
  default     = []
}

variable "create_virtual_network" {
  description = <<-EOT
    Set to false to skip VNet creation and instead consume a pre-existing VNet
    by name in the given resource group (subnets/peerings still managed by
    this module). Default: true.
  EOT
  type    = bool
  default = true
}

variable "subnets" {
  description = <<-EOT
    Map of subnets. Key is subnet name. Values support standard azurerm_subnet
    arguments. `nsg_id` and `route_table_id` create the respective subnet
    associations.
  EOT
  type = map(object({
    address_prefixes  = list(string)
    nsg_id            = optional(string)
    route_table_id    = optional(string)
    service_endpoints = optional(list(string), [])
    delegations = optional(list(object({
      name = string
      service_delegation = object({
        name    = string
        actions = optional(list(string), [])
      })
    })), [])
    private_endpoint_network_policies_enabled     = optional(bool, true)
    private_link_service_network_policies_enabled = optional(bool, true)
  }))
  default = {}
}

# ---------------------------------------------------------------------------
# Hub peering
# ---------------------------------------------------------------------------

variable "peer_to_hub" {
  description = "Create bidirectional VNet peering with the hub VNet."
  type        = bool
  default     = false
}

variable "hub_vnet_id" {
  description = <<-EOT
    Full resource ID of the hub VNet. Required if peer_to_hub = true.
    The module derives hub vnet name + resource group from this ID.
  EOT
  type    = string
  default = null
}

variable "hub_to_spoke_use_remote_gateways" {
  description = "Whether the spoke uses the hub's gateway transit. Default: true."
  type        = bool
  default     = true
}

variable "spoke_to_hub_allow_gateway_transit" {
  description = "Whether the hub allows gateway transit to this spoke. Default: true."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------------
# Optional hub-direction UDRs (created in the spoke VNet's resource group)
# ---------------------------------------------------------------------------

variable "add_route_to_hubgw" {
  description = "Create a route table 'udr-hubgw-<region_alias>' routing 0.0.0.0/0 to hub_default_gateway."
  type        = bool
  default     = false
}

variable "add_route_to_hubtrust" {
  description = "Create a route table 'udr-hubtrust-<region_alias>' routing the trust prefix to hub_default_gateway."
  type        = bool
  default     = false
}

variable "hub_default_gateway" {
  description = "Next-hop IP used by the hubgw/hubtrust route tables. Required when add_route_to_hubgw or add_route_to_hubtrust is true."
  type        = string
  default     = null
}

variable "hubtrust_address_prefix" {
  description = "CIDR routed through hub_default_gateway in the hubtrust UDR. Default 10.0.0.0/8."
  type        = string
  default     = "10.0.0.0/8"
}

variable "tags" {
  description = "Tags applied to all resources created by this module."
  type        = map(string)
  default     = {}
}
