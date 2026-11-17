module "Dns-zone" {
  source  = "../../Modules/PrivateDNSZone"
  rg-name = module.resourceGroup.ResourceGroup-name
  vnet-id = module.Vnet.vnetId
}

