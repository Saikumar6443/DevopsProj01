
resource "azurerm_linux_virtual_machine_scale_set" "vmss" {
  name                = var.vmss_name
  resource_group_name = var.rg_name
  location            = var.location

  sku       = var.vm_size
  instances = var.instances

  admin_username = var.vmss-username//data.azurerm_key_vault_secret.vmssusername.value
  admin_password = var.vmss-password//data.azurerm_key_vault_secret.vmsspassword.value
  disable_password_authentication = false

#   admin_ssh_key {
#     username   = var.admin_username
#     public_key = file(var.public_key_path)
#   }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "vmss-nic"
    primary = true

    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = var.subnet_id

      load_balancer_backend_address_pool_ids = [
        var.lb_backend_pool_id
      ]
    }
  }

  upgrade_mode = "Automatic"
}


# data "azurerm_key_vault_secret" "vmssusername" {
#     name         = "vmssusername"
#   key_vault_id = var.key_vault_id
# }

# data "azurerm_key_vault_secret" "vmsspassword" {
#     name         = "vmsspassword"
#   key_vault_id = var.key_vault_id
# }


