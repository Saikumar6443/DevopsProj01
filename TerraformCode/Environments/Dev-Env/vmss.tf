# module "vmss" {
#   source = "../../Modules/VMSS"
#   vmss_name = "vmss01"
#   rg_name = "RG-DEV-02"//module.resourceGroup.ResourceGroup-name
#   location = "Central India"//module.resourceGroup.ResourceGroup-location
#   vm_size = "Standard_D2s_v5" 
#   instances = 2
#   subnet_id = module.Backendsubnet.subnetId
#   lb_backend_pool_id = module.LoadBalancer_IP.backend_address_pool_id
#   key_vault_id = module.keyvault01.key_vault_id
#   vmss-username = var.vmss_username
#   vmss-password = var.vmss_password
# }