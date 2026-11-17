module "azuresql-server" {
  source             = "../../Modules/AzureSQLDatabase"
  sqlservername      = "firstserver4545125555"
  rg-name            = module.resourceGroup.ResourceGroup-name
  rg-location        = "Central US" //module.resourceGroup.ResourceGroup-location
  key_vault_id = module.keyvault01.key_vault_id
  
  # sqladminuser       = "saikumar01"
  # sql_admin_password = "s@inarani29042026"
}

# resource "azurerm_mssql_firewall_rule" "home" {
#   name      = "HomeNetwork"
#   server_id = module.azuresql-server.mssqlserverid

#   start_ip_address = "49.37.153.239"
#   end_ip_address   = "49.37.153.239"
# }

# resource "azurerm_mssql_firewall_rule" "AzureVM" {
#   name      = "AzureVMNetwork"
#   server_id = module.azuresql-server.mssqlserverid

#   start_ip_address = "10.0.1.4"
#   end_ip_address   = "10.0.1.4"
# }