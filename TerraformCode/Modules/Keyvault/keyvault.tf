data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "kv" {
  name                = var.kv-dev
  location            = var.rg-location
  resource_group_name = var.rg-name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"
  rbac_authorization_enabled = true

  //soft_delete_retention_days = 7
  purge_protection_enabled   = false
}

resource "azurerm_key_vault_secret" "SqlCS" {
  name         = "Sql-CS"
  value        = var.CS
  key_vault_id = azurerm_key_vault.kv.id
}


# resource "azurerm_key_vault_secret" "VM_username" {
#   name         = "vm-username"
#   value        = var.vm-username
#   key_vault_id = azurerm_key_vault.kv.id
#   depends_on = [azurerm_role_assignment.terraform_kv_secrets]
# }

# resource "azurerm_key_vault_secret" "vm_password" {
#   name         = "vm-password"
#   value        = var.vm-password
#   key_vault_id = azurerm_key_vault.kv.id

#   depends_on = [azurerm_role_assignment.terraform_kv_secrets]
# }



# resource "azurerm_key_vault_secret" "sql-username" {
#   name         = "sql-username"
#   value        = var.sql-username
#   key_vault_id = azurerm_key_vault.kv.id

#   depends_on = [azurerm_role_assignment.terraform_kv_secrets]
# }

# resource "azurerm_key_vault_secret" "sql-password" {
#   name         = "sql-password"
#   value        = var.sql-password
#   key_vault_id = azurerm_key_vault.kv.id

#   depends_on = [azurerm_role_assignment.terraform_kv_secrets]
# }

# resource "azurerm_key_vault_secret" "vmss-username" {
#   name         = "vmss-username"
#   value        = var.vmss-username
#   key_vault_id = azurerm_key_vault.kv.id

#   depends_on = [azurerm_role_assignment.terraform_kv_secrets]
# }

# resource "azurerm_key_vault_secret" "vmss-password" {
#   name         = "vmss-password"
#   value        = var.vmss-password
#   key_vault_id = azurerm_key_vault.kv.id

#   depends_on = [azurerm_role_assignment.terraform_kv_secrets]
# }



# resource "azurerm_role_assignment" "terraform_kv_secrets" {
#   scope                = azurerm_key_vault.kv.id
#   role_definition_name = "Key Vault Secrets Officer"
#   principal_id         = data.azurerm_client_config.current.object_id
# }

# resource "time_sleep" "wait_for_rbac" {
#   depends_on      = [azurerm_role_assignment.terraform_kv_secrets]
#   create_duration = "60s"
# }

