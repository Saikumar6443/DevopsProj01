provider "azurerm" {
  features {}
  # subscription_id = "xx"
  # tenant_id       = "xx"
  # client_id       = "xx"
  # client_secret   = "xx"

}

terraform {
  backend "azurerm" {
    # access_key           = "xx"
    storage_account_name = "monufirststorage7955252"
    container_name       = "firstcon"
    key                  = "tfstate.dev"
  }
}


