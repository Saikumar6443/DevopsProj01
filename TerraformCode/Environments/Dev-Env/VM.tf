module "VirtualMachine" {
  source      = "../../Modules/VM"
  vmname      = "MyVM01"
  # vmusername  = "azureuser01"
  # vmpassword  = "Password@2026"
  rg-name     = module.resourceGroup.ResourceGroup-name
  rg-location = module.resourceGroup.ResourceGroup-location
  nic_id      = module.networkInterface.nic_Id

  key_vault_id = module.keyvault01.key_vault_id
  
}