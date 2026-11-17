resource "azurerm_resource_group" "rg" {
  name     = var.rg-name
  location = var.loc-name

   lifecycle {
     create_before_destroy = true
   }

  tags = var.tags
}