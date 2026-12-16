module "keyvault01" {
  source = "../../Modules/Keyvault"
  kv-dev = "keyvault7915252152452"
  tenant_id = "3804a943-a5dd-48b6-abcf-5566e40017e7"
  vm-username = var.vm_username
  vm-password = var.vm_password
  sql-username = var.sql_username
  sql-password = var.sql_password
  CS = var.connstring
  vmss-username = var.vmss-username
  vmss-password = var.vmss-password
  rg-name = module.resourceGroup.ResourceGroup-name
  rg-location = module.resourceGroup.ResourceGroup-location

}