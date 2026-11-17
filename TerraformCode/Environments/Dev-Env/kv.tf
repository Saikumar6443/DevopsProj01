module "keyvault01" {
  source = "../../Modules/Keyvault"
  kv-dev = "keyvault5656222558555"
  tenant_id = "2e7992fb-76d1-4d7e-9430-bff0276e3520"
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