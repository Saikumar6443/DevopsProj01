resource "azurerm_network_interface" "nic" {
  name                = var.NICname
  location            = var.rg-location
  resource_group_name = var.rg-name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnetId
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.pipId
  }
}

