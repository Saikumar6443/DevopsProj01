module "AKS" {
  source = "../../Modules/AKSCluster"

  aks_name    = "digiscan-dev-aks"
  rg_name     = module.resourceGroup.ResourceGroup-name
  rg_location = module.resourceGroup.ResourceGroup-location
  dns_prefix  = "digiscan-dev"
  node_count  = 2
  vm_size     = "Standard_D2s_v5"
}