module "keyvault01" {
  source = "../../Modules/Keyvault"
  kv-dev = "keyvault7915252152452"
  vm-username = var.vm_username
  vm-password = var.vm_password
  sql-username = var.sql_username
  sql-password = var.sql_password
  CS = module.azuresql-server.connstring
  vmss-username = var.vmss_username
  vmss-password = var.vmss_password
  rg-name = module.resourceGroup.ResourceGroup-name
  rg-location = module.resourceGroup.ResourceGroup-location

}