output "Lb_Id" {
  value = azurerm_lb.lb.id
}

output "backend_address_pool_id" {
  value = azurerm_lb_backend_address_pool.backend.id
}