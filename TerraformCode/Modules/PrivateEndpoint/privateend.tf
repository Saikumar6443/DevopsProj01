resource "azurerm_private_endpoint" "my_terraform_endpoint" {
  name                = "private-endpoint-sql"
  location            = var.rg-location
  resource_group_name = var.rg-name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "private-serviceconnection"
    private_connection_resource_id = var.sqlserver-id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "dns-zone-group"
    private_dns_zone_ids = var.dnszoneid   //[azurerm_private_dns_zone.my_terraform_dns_zone.id]
  }
}

