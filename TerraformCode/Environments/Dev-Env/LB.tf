module "LoadBalancer_IP" {
  source = "../../Modules/LoadBalancer"
  pip-lb-dev = "LBIP01"
  rg-name = module.resourceGroup.ResourceGroup-name
  rg-location = module.resourceGroup.ResourceGroup-location
  lb-dev = "LB01"
  backend-pool = "backendpool01"
  http-probe = "HealthProbe01"
  http-rule = "Httprule01"
  backendport = 5000
  frontendport = 80

}

resource "azurerm_network_interface_backend_address_pool_association" "assoc" {
  network_interface_id    = module.networkInterface.nic_Id   # your NIC output
  ip_configuration_name   = "internal"         # must match the NIC's ip_configuration name
  backend_address_pool_id = module.LoadBalancer_IP.backend_address_pool_id 
}