module "Vnet" {
  source     = "../../Modules/VNET"
  vnetname   = "Vnet01-dev-01"
  vnetcidr   = ["10.0.0.0/16"]
  rgname     = module.resourceGroup.ResourceGroup-name
  rglocation = module.resourceGroup.ResourceGroup-location
}