module "VirtualMachine" {
  source      = "../../Modules/VM"
  vmname      = "MyVM01"
  vm-username  = var.vm_username
  vm-password  = var.vm_password
  rg-name     = module.resourceGroup.ResourceGroup-name
  rg-location = module.resourceGroup.ResourceGroup-location
  nic_id      = module.networkInterface.nic_Id

  key_vault_id = module.keyvault01.key_vault_id
  
}