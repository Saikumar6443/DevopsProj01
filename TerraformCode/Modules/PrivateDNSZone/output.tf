output "private-dns-zone-id" {
  value = azurerm_private_dns_zone.my_terraform_dns_zone.id
}

output "Dns-vnet-link" {
  value = azurerm_private_dns_zone_virtual_network_link.my_terraform_vnet_link.id
}