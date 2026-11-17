module "NetworkSecurityGroup" {
  source      = "../../Modules/NSG"
  NSGNAME     = "NSG01"
  rg-location = module.resourceGroup.ResourceGroup-location
  rg-name     = module.resourceGroup.ResourceGroup-name
}