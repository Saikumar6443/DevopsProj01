module "keyvault01" {
  source = "../../Modules/Keyvault"
  kv-dev = "keyvault7915252152452"
 
  CS = module.azuresql-server.connstring
  
  rg-name = module.resourceGroup.ResourceGroup-name
  rg-location = module.resourceGroup.ResourceGroup-location
  # vm-username = var.vm_username
  # vm-password = var.vm_password
  # sql-username = var.sql_username
  # sql-password = var.sql_password
  # vmss-username = var.vmss_username
  # vmss-password = var.vmss_password

}