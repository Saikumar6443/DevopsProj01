module "azuresql-server" {
  source             = "../../Modules/AzureSQLDatabase"
  sqlservername      = "projserver78955252122"
  rg-name            = module.resourceGroup.ResourceGroup-name
  rg-location        = "Central US" //module.resourceGroup.ResourceGroup-location
  sql-username = var.sql_username
  sql-password = var.sql_password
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