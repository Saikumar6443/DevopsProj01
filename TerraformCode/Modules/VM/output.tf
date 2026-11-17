output "VM_Id" {
  value = azurerm_linux_virtual_machine.vm.id
}

//New VM outputs

output "vm_id" {
  value = azurerm_linux_virtual_machine.vm.id
}

output "vm_size" {
  value = azurerm_linux_virtual_machine.vm.size
}

output "private_ip" {
    value = azurerm_linux_virtual_machine.vm.private_ip_address
}

output "admin_username" {
  value = azurerm_linux_virtual_machine.vm.admin_username
}