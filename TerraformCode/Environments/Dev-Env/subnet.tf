module "Backendsubnet" {
  source        = "../../Modules/Subnet"
  subnet-name   = "BackendSubnet-dev-01"
  subnetcidr    = ["10.0.1.0/24"]
  rg-name       = module.resourceGroup.ResourceGroup-name
  vnet-name     = module.Vnet.vnetnamee
  nsgid         = module.NetworkSecurityGroup.nsgId
  associate_nsg = true
  depends_on    = [module.Vnet]
}

module "privatesubnet" {
  source        = "../../Modules/Subnet"
  subnet-name   = "PrivateSubnet-dev-01"
  subnetcidr    = ["10.0.2.0/24"]
  rg-name       = module.resourceGroup.ResourceGroup-name
  vnet-name     = module.Vnet.vnetnamee
  nsgid         = null
  associate_nsg = false
  depends_on    = [module.Vnet]
}