output "vmss-id" {
 value = azurerm_linux_virtual_machine_scale_set.vmss.id
}

output "vmssname" {
  value = azurerm_linux_virtual_machine_scale_set.vmss.name
}