module "networkInterface" {
  source      = "../../Modules/NetworkInterface"
  NICname     = "NIC01"
  rg-location = module.resourceGroup.ResourceGroup-location
  rg-name     = module.resourceGroup.ResourceGroup-name
  subnetId    = module.Backendsubnet.subnetId
  pipId       = module.publicIp.pipId
  depends_on  = [module.Backendsubnet]
}

