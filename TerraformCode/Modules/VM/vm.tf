resource "azurerm_linux_virtual_machine" "vm" {
  name                = var.vmname 
  resource_group_name = var.rg-name
  location            = var.rg-location
  size                = "Standard_D2s_v5"

  admin_username      = var.vm-username//data.azurerm_key_vault_secret.vm_username.value
  admin_password      = var.vm-password//data.azurerm_key_vault_secret.vm_password.value
  disable_password_authentication = false

  network_interface_ids = [
    var.nic_id
  ]

   identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}



# data "azurerm_key_vault_secret" "vm_username" {
#   name         = "vm-username"
#   key_vault_id = var.key_vault_id
# }

# data "azurerm_key_vault_secret" "vm_password" {
#   name         = "vm-password"
#   key_vault_id = var.key_vault_id
# }


# data "azurerm_virtual_machine" "newvm" {
#   name                = "VM02"
#   resource_group_name = "RG-DEV-02"
# }

