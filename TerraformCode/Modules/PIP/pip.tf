resource "azurerm_public_ip" "pip" {
  name                = var.pipname
  location            = var.rg-location
  resource_group_name = var.rg-name

  allocation_method = "Static"
  sku               = "Standard"
}