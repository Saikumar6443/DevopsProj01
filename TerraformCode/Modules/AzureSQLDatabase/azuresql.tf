resource "azurerm_mssql_server" "sql_server" {
  name                         = var.sqlservername //"sql-server-dev-unique12345"
  resource_group_name          = var.rg-name
  location                     = var.rg-location
  version                      = "12.0"
  administrator_login          = var.sql-username//data.azurerm_key_vault_secret.sql_username.value
  administrator_login_password = var.sql-password//data.azurerm_key_vault_secret.sql_password.value
}

resource "azurerm_mssql_database" "sql_db" {
  name      = "sqldb-dev"
  server_id = azurerm_mssql_server.sql_server.id
  sku_name  = "Basic"
}


# data "azurerm_key_vault_secret" "sql_username" {
#   name         = "sql-username"
#   key_vault_id = var.key_vault_id
# }

# data "azurerm_key_vault_secret" "sql_password" {
#   name         = "sql-password"
#   key_vault_id = var.key_vault_id
# }


