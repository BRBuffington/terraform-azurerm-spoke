# terraform-azurerm-spoke

Reusable Terraform submodules for building Azure hub-and-spoke networking:

| Submodule | Purpose |
|---|---|
| [`modules/nsg`](modules/nsg) | Network Security Group + optional rules + optional flow logs |
| [`modules/udr`](modules/udr) | User-Defined Route table + optional route entries |
| [`modules/spoke`](modules/spoke) | Spoke VNet + subnets + subnet associations + optional hub peering + optional hub-direction UDRs |

Tagged releases follow semver. The `terraform-azure-subscription-resources` stack consumes these at `v2.0.0`.

## Usage

```hcl
module "nsg" {
  source              = "git::https://github.com/BRBuffington/terraform-azurerm-spoke.git//modules/nsg?ref=v2.0.0"
  name                = "nsg-app-eus2"
  location            = "eastus2"
  resource_group_name = "rg-network-eus2"
  rules = {
    AllowHttpsInbound = {
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "Internet"
      destination_address_prefix = "*"
    }
  }
  tags = { env = "prd" }
}

module "udr" {
  source              = "git::https://github.com/BRBuffington/terraform-azurerm-spoke.git//modules/udr?ref=v2.0.0"
  name                = "udr-app-eus2"
  location            = "eastus2"
  resource_group_name = "rg-network-eus2"
  routes = {
    to-firewall = {
      address_prefix         = "0.0.0.0/0"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.10.0.4"
    }
  }
}

module "spoke" {
  source = "git::https://github.com/BRBuffington/terraform-azurerm-spoke.git//modules/spoke?ref=v2.0.0"

  providers = {
    azurerm     = azurerm
    azurerm.hub = azurerm.hub
  }

  virtual_network_name = "vnet-app-eus2"
  resource_group_name  = "rg-network-eus2"
  location             = "eastus2"
  address_space        = ["10.20.0.0/16"]

  subnets = {
    "snet-app" = {
      address_prefixes = ["10.20.1.0/24"]
      nsg_id           = module.nsg.id
      route_table_id   = module.udr.id
    }
  }

  peer_to_hub        = true
  hub_vnet_id        = "/subscriptions/.../resourceGroups/rg-network-hub-eus2/providers/Microsoft.Network/virtualNetworks/vnet-hub-eus2"
  hub_default_gateway = "10.10.0.4"
  add_route_to_hubgw  = true

  tags = { env = "prd" }
}
```

## Provider aliases

The `spoke` submodule requires a `configuration_aliases = [azurerm.hub]` entry. Pass an `azurerm` provider configured for the spoke subscription **and** an `azurerm.hub` provider configured for the hub subscription via the `providers = { ... }` block. The two providers can target the same subscription if the hub VNet is co-located.

## License

MIT — see [LICENSE](LICENSE).
