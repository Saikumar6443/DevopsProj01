output "mssqlserverid" {
  value = azurerm_mssql_server.sql_server.id
}

output "connstring" {
  value = "Server=tcp:${azurerm_mssql_server.sql_server.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.sql_db.name};User ID=${var.sql-username};Password=${var.sql-password};Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"

  sensitive = true
}