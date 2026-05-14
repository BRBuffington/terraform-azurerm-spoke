locals {
  # Region alias = last token of the resource group name (matches the stack's
  # convention: rg-network-eus2 -> "eus2"). Used to name hub-direction UDRs.
  region_alias = reverse(split("-", var.resource_group_name))[0]

  # Parse the hub vnet ID (when supplied) into name + resource group so the
  # hub-side peering can target it via the azurerm.hub provider alias.
  hub_id_parts            = var.hub_vnet_id == null ? [] : split("/", var.hub_vnet_id)
  hub_vnet_name           = length(local.hub_id_parts) >= 9 ? local.hub_id_parts[8] : null
  hub_vnet_resource_group = length(local.hub_id_parts) >= 5 ? local.hub_id_parts[4] : null

  peering_enabled = var.peer_to_hub && var.hub_vnet_id != null
}

# ---------------------------------------------------------------------------
# VNet (optional)
# ---------------------------------------------------------------------------

resource "azurerm_virtual_network" "this" {
  count = var.create_virtual_network ? 1 : 0

  name                = var.virtual_network_name
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = var.address_space
  dns_servers         = var.dns_servers
  tags                = var.tags
}

data "azurerm_virtual_network" "existing" {
  count               = var.create_virtual_network ? 0 : 1
  name                = var.virtual_network_name
  resource_group_name = var.resource_group_name
}

locals {
  vnet_id   = var.create_virtual_network ? azurerm_virtual_network.this[0].id : data.azurerm_virtual_network.existing[0].id
  vnet_name = var.create_virtual_network ? azurerm_virtual_network.this[0].name : data.azurerm_virtual_network.existing[0].name
}

# ---------------------------------------------------------------------------
# Subnets
# ---------------------------------------------------------------------------

resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                                          = each.key
  resource_group_name                           = var.resource_group_name
  virtual_network_name                          = local.vnet_name
  address_prefixes                              = each.value.address_prefixes
  service_endpoints                             = try(each.value.service_endpoints, [])
  private_endpoint_network_policies_enabled     = try(each.value.private_endpoint_network_policies_enabled, true)
  private_link_service_network_policies_enabled = try(each.value.private_link_service_network_policies_enabled, true)

  dynamic "delegation" {
    for_each = try(each.value.delegations, [])
    content {
      name = delegation.value.name
      service_delegation {
        name    = delegation.value.service_delegation.name
        actions = try(delegation.value.service_delegation.actions, [])
      }
    }
  }

  depends_on = [azurerm_virtual_network.this]
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = { for k, v in var.subnets : k => v.nsg_id if try(v.nsg_id, null) != null }

  subnet_id                 = azurerm_subnet.this[each.key].id
  network_security_group_id = each.value
}

resource "azurerm_subnet_route_table_association" "this" {
  for_each = { for k, v in var.subnets : k => v.route_table_id if try(v.route_table_id, null) != null }

  subnet_id      = azurerm_subnet.this[each.key].id
  route_table_id = each.value
}

# ---------------------------------------------------------------------------
# VNet peering (both directions)
# ---------------------------------------------------------------------------

resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  count                        = local.peering_enabled ? 1 : 0
  name                         = "peer-${local.vnet_name}-to-hub"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = local.vnet_name
  remote_virtual_network_id    = var.hub_vnet_id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = false
  use_remote_gateways          = var.hub_to_spoke_use_remote_gateways
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  provider                     = azurerm.hub
  count                        = local.peering_enabled ? 1 : 0
  name                         = "peer-hub-to-${local.vnet_name}"
  resource_group_name          = local.hub_vnet_resource_group
  virtual_network_name         = local.hub_vnet_name
  remote_virtual_network_id    = local.vnet_id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true
  allow_gateway_transit        = var.spoke_to_hub_allow_gateway_transit
  use_remote_gateways          = false
}

# ---------------------------------------------------------------------------
# Hub-direction UDRs (named to match stack convention: udr-hubgw-<region>)
# ---------------------------------------------------------------------------

resource "azurerm_route_table" "hubgw" {
  count                         = var.add_route_to_hubgw ? 1 : 0
  name                          = "udr-hubgw-${local.region_alias}"
  location                      = var.location
  resource_group_name           = var.resource_group_name
  disable_bgp_route_propagation = false
  tags                          = var.tags
}

resource "azurerm_route" "hubgw_default" {
  count                  = var.add_route_to_hubgw ? 1 : 0
  name                   = "to-hub-default"
  resource_group_name    = var.resource_group_name
  route_table_name       = azurerm_route_table.hubgw[0].name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = var.hub_default_gateway
}

resource "azurerm_route_table" "hubtrust" {
  count                         = var.add_route_to_hubtrust ? 1 : 0
  name                          = "udr-hubtrust-${local.region_alias}"
  location                      = var.location
  resource_group_name           = var.resource_group_name
  disable_bgp_route_propagation = false
  tags                          = var.tags
}

resource "azurerm_route" "hubtrust_default" {
  count                  = var.add_route_to_hubtrust ? 1 : 0
  name                   = "to-hub-trust"
  resource_group_name    = var.resource_group_name
  route_table_name       = azurerm_route_table.hubtrust[0].name
  address_prefix         = var.hubtrust_address_prefix
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = var.hub_default_gateway
}
