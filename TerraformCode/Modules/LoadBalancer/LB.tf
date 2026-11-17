resource "azurerm_public_ip" "lb_pip" {
  name                = var.pip-lb-dev
  location            = var.rg-location
  resource_group_name = var.rg-name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_lb" "lb" {
  name                = var.lb-dev
  location            = var.rg-location
  resource_group_name = var.rg-name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "frontend"
    public_ip_address_id = azurerm_public_ip.lb_pip.id
  }
}

resource "azurerm_lb_backend_address_pool" "backend" {
  name            = var.backend-pool
  loadbalancer_id = azurerm_lb.lb.id
}

resource "azurerm_lb_probe" "probe" {
  name            = var.http-probe 
  loadbalancer_id = azurerm_lb.lb.id
  protocol        = "Tcp"
  port            = 80
}

resource "azurerm_lb_rule" "http" {
  name                           = var.http-rule
  loadbalancer_id                = azurerm_lb.lb.id
  protocol                       = "Tcp"
  frontend_port                  = var.frontendport
  backend_port                   = var.backendport
  frontend_ip_configuration_name = "frontend"
  backend_address_pool_ids       = [
    azurerm_lb_backend_address_pool.backend.id
  ]
  probe_id = azurerm_lb_probe.probe.id
}



